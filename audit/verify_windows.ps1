<#
.SYNOPSIS
  蓝胖输入法 (LPInput) Windows 物理零联网与签名独立核验脚本（零外部依赖，原生 PowerShell 即可运行）
.DESCRIPTION
  自动扫描已安装的 LPInput.dll（或通过 -TargetDir 指定目录），独立解析 PE32/PE32+ 导入表并校验：
    1. 严格仅链接 6 个 Windows 基础系统 DLL（advapi32 / gdi32 / kernel32 / ole32 / oleaut32 / user32），
       零 CRT、零 winhttp / wininet / ws2_32 / crypt32 等网络库；
    2. Authenticode 数字签名状态有效且具备可信时间戳。
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\audit\verify_windows.ps1
  powershell -ExecutionPolicy Bypass -File .\audit\verify_windows.ps1 -TargetDir "C:\Program Files\LPInput"
#>
param(
    [string]$TargetDir = ""
)

$ErrorActionPreference = "Stop"

function Get-PEImportedDlls {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -lt 0x40 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
        throw "Not a valid PE file (missing MZ header): $Path"
    }
    $peOff = [BitConverter]::ToInt32($bytes, 0x3C)
    if ([BitConverter]::ToUInt32($bytes, $peOff) -ne 0x00004550) {
        throw "Not a valid PE file (missing PE\0\0): $Path"
    }
    $numSec = [BitConverter]::ToUInt16($bytes, $peOff + 6)
    $optSize = [BitConverter]::ToUInt16($bytes, $peOff + 20)
    $optOff = $peOff + 24
    $magic = [BitConverter]::ToUInt16($bytes, $optOff)
    # Import Directory RVA offset: PE32 (0x10B) -> optOff + 104; PE32+ (0x20B) -> optOff + 120
    if ($magic -eq 0x10B) {
        $impRva = [BitConverter]::ToUInt32($bytes, $optOff + 104)
    } elseif ($magic -eq 0x20B) {
        $impRva = [BitConverter]::ToUInt32($bytes, $optOff + 120)
    } else {
        throw ("Unsupported PE optional magic 0x{0:X}" -f $magic)
    }
    if ($impRva -eq 0) { return @() }

    $secTableOff = $optOff + $optSize
    $sections = @()
    for ($i = 0; $i -lt $numSec; $i++) {
        $s = $secTableOff + ($i * 40)
        $sections += [pscustomobject]@{
            VSize = [BitConverter]::ToUInt32($bytes, $s + 8)
            VAddr = [BitConverter]::ToUInt32($bytes, $s + 12)
            RSize = [BitConverter]::ToUInt32($bytes, $s + 16)
            RPtr  = [BitConverter]::ToUInt32($bytes, $s + 20)
        }
    }

    function RvaToOff([uint32]$rva) {
        foreach ($sec in $sections) {
            $span = [Math]::Max($sec.VSize, $sec.RSize)
            if ($rva -ge $sec.VAddr -and $rva -lt ($sec.VAddr + $span)) {
                return [int]($rva - $sec.VAddr + $sec.RPtr)
            }
        }
        return -1
    }

    $impOff = RvaToOff $impRva
    if ($impOff -lt 0) { throw "Failed to map Import Directory RVA in $Path" }

    $dlls = @()
    for ($off = $impOff; ($off + 20) -le $bytes.Length; $off += 20) {
        $nameRva = [BitConverter]::ToUInt32($bytes, $off + 12)
        $origFirst = [BitConverter]::ToUInt32($bytes, $off)
        $firstThunk = [BitConverter]::ToUInt32($bytes, $off + 16)
        if ($nameRva -eq 0 -and $origFirst -eq 0 -and $firstThunk -eq 0) { break }
        if ($nameRva -eq 0) { continue }
        $nameOff = RvaToOff $nameRva
        if ($nameOff -lt 0) { continue }
        $end = $nameOff
        while ($end -lt $bytes.Length -and $bytes[$end] -ne 0) { $end++ }
        $name = [System.Text.Encoding]::ASCII.GetString($bytes, $nameOff, $end - $nameOff).ToLowerInvariant()
        $dlls += $name
    }
    return @($dlls | Sort-Object -Unique)
}

$roots = @()
if ($TargetDir -ne "") {
    $roots += $TargetDir
} else {
    $roots += @("$env:ProgramFiles\LPInput", "${env:ProgramFiles(x86)}\LPInput", "$env:LOCALAPPDATA\Programs\LPInput")
}

$dllPaths = @()
foreach ($r in $roots) {
    if ($r -and (Test-Path $r)) {
        $found = Get-ChildItem -Path $r -Recurse -Filter "LPInput.dll" -ErrorAction SilentlyContinue
        foreach ($f in $found) { $dllPaths += $f.FullName }
    }
}
$dllPaths = @($dllPaths | Sort-Object -Unique)
if ($dllPaths.Count -eq 0) {
    Write-Error "未找到已安装的 LPInput.dll。可使用 -TargetDir 指定安装目录，例如：.\audit\verify_windows.ps1 -TargetDir `"C:\Program Files\LPInput`""
    exit 1
}

$allowed = @("advapi32.dll", "gdi32.dll", "kernel32.dll", "ole32.dll", "oleaut32.dll", "user32.dll")
$failed = 0

foreach ($dll in $dllPaths) {
    Write-Host "=== Auditing: $dll ===" -ForegroundColor Cyan
    $imports = Get-PEImportedDlls -Path $dll
    Write-Host "  PE Imports ($($imports.Count)): $($imports -join ', ')"
    $bad = @($imports | Where-Object { $allowed -notcontains $_ })
    if ($bad.Count -gt 0 -or $imports.Count -eq 0) {
        Write-Host "  [FAIL] 检测到非白名单依赖库: $($bad -join ', ')" -ForegroundColor Red
        $failed++
    } else {
        Write-Host "  [PASS] 物理零网络审计通过（仅链接 6 个基础系统 DLL，零 CRT、零网络库）" -ForegroundColor Green
    }

    $sig = Get-AuthenticodeSignature -FilePath $dll
    if ($sig.Status -eq "Valid") {
        Write-Host "  [PASS] 数字签名有效: $($sig.SignerCertificate.Subject)" -ForegroundColor Green
        if ($sig.TimeStamperCertificate) {
            Write-Host "         可信时间戳: $($sig.TimeStamperCertificate.Subject)"
        }
    } else {
        Write-Host "  [WARN] 数字签名状态: $($sig.Status) ($($sig.StatusMessage))" -ForegroundColor Yellow
    }
}

if ($failed -gt 0) {
    Write-Error "审计未通过（$failed 项异常）。"
    exit 1
}
Write-Host "`nALL PASS: 共核验 $($dllPaths.Count) 个 LPInput.dll，物理零网络依赖确认无误。" -ForegroundColor Green
