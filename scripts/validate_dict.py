#!/usr/bin/env python3
"""Validate LPInput domain dictionaries against the 412 standard Mandarin syllables."""
import glob
import os
import sys

VALID_SYLLABLES = {
    "a", "ai", "an", "ang", "ao", "ba", "bai", "ban", "bang", "bao", "bei", "ben",
    "beng", "bi", "bian", "biao", "bie", "bin", "bing", "bo", "bu", "ca", "cai", "can",
    "cang", "cao", "ce", "cen", "ceng", "cha", "chai", "chan", "chang", "chao", "che", "chen",
    "cheng", "chi", "chong", "chou", "chu", "chua", "chuai", "chuan", "chuang", "chui", "chun", "chuo",
    "ci", "cong", "cou", "cu", "cuan", "cui", "cun", "cuo", "da", "dai", "dan", "dang",
    "dao", "de", "dei", "den", "deng", "di", "dia", "dian", "diao", "die", "ding", "diu",
    "dong", "dou", "du", "duan", "dui", "dun", "duo", "e", "ei", "en", "eng", "er",
    "fa", "fan", "fang", "fei", "fen", "feng", "fo", "fou", "fu", "ga", "gai", "gan",
    "gang", "gao", "ge", "gei", "gen", "geng", "gong", "gou", "gu", "gua", "guai", "guan",
    "guang", "gui", "gun", "guo", "ha", "hai", "han", "hang", "hao", "he", "hei", "hen",
    "heng", "hong", "hou", "hu", "hua", "huai", "huan", "huang", "hui", "hun", "huo", "ji",
    "jia", "jian", "jiang", "jiao", "jie", "jin", "jing", "jiong", "jiu", "ju", "juan", "jue",
    "jun", "ka", "kai", "kan", "kang", "kao", "ke", "kei", "ken", "keng", "kong", "kou",
    "ku", "kua", "kuai", "kuan", "kuang", "kui", "kun", "kuo", "la", "lai", "lan", "lang",
    "lao", "le", "lei", "leng", "li", "lia", "lian", "liang", "liao", "lie", "lin", "ling",
    "liu", "lo", "long", "lou", "lu", "luan", "lun", "luo", "lv", "lve", "ma", "mai",
    "man", "mang", "mao", "me", "mei", "men", "meng", "mi", "mian", "miao", "mie", "min",
    "ming", "miu", "mo", "mou", "mu", "na", "nai", "nan", "nang", "nao", "ne", "nei",
    "nen", "neng", "ni", "nian", "niang", "niao", "nie", "nin", "ning", "niu", "nong", "nou",
    "nu", "nuan", "nun", "nuo", "nv", "nve", "o", "ou", "pa", "pai", "pan", "pang",
    "pao", "pei", "pen", "peng", "pi", "pian", "piao", "pie", "pin", "ping", "po", "pou",
    "pu", "qi", "qia", "qian", "qiang", "qiao", "qie", "qin", "qing", "qiong", "qiu", "qu",
    "quan", "que", "qun", "ran", "rang", "rao", "re", "ren", "reng", "ri", "rong", "rou",
    "ru", "rua", "ruan", "rui", "run", "ruo", "sa", "sai", "san", "sang", "sao", "se",
    "sen", "seng", "sha", "shai", "shan", "shang", "shao", "she", "shei", "shen", "sheng", "shi",
    "shou", "shu", "shua", "shuai", "shuan", "shuang", "shui", "shun", "shuo", "si", "song", "sou",
    "su", "suan", "sui", "sun", "suo", "ta", "tai", "tan", "tang", "tao", "te", "tei",
    "teng", "ti", "tian", "tiao", "tie", "ting", "tong", "tou", "tu", "tuan", "tui", "tun",
    "tuo", "wa", "wai", "wan", "wang", "wei", "wen", "weng", "wo", "wu", "xi", "xia",
    "xian", "xiang", "xiao", "xie", "xin", "xing", "xiong", "xiu", "xu", "xuan", "xue", "xun",
    "ya", "yan", "yang", "yao", "ye", "yi", "yin", "ying", "yo", "yong", "you", "yu",
    "yuan", "yue", "yun", "za", "zai", "zan", "zang", "zao", "ze", "zei", "zen", "zeng",
    "zha", "zhai", "zhan", "zhang", "zhao", "zhe", "zhei", "zhen", "zheng", "zhi", "zhong", "zhou",
    "zhu", "zhua", "zhuai", "zhuan", "zhuang", "zhui", "zhun", "zhuo", "zi", "zong", "zou", "zu",
    "zuan", "zui", "zun", "zuo",
}


def is_cjk(ch: str) -> bool:
    cp = ord(ch)
    return (0x4E00 <= cp <= 0x9FFF) or (0x3400 <= cp <= 0x4DBF) or (0xF900 <= cp <= 0xFAFF)


def validate_file(path: str) -> tuple[int, list[str]]:
    errors: list[str] = []
    seen: set[tuple[str, str]] = set()
    count = 0
    with open(path, "r", encoding="utf-8") as f:
        for lineno, raw in enumerate(f, 1):
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split("\t")
            if len(parts) < 2 or len(parts) > 3:
                errors.append(f"{path}:{lineno}: expected 2-3 tab-separated columns: {line!r}")
                continue
            word, key = parts[0], parts[1]
            if not word or not all(is_cjk(c) for c in word):
                errors.append(f"{path}:{lineno}: non-CJK characters in word {word!r}")
                continue
            syls = key.split("'")
            if len(syls) != len(word):
                errors.append(f"{path}:{lineno}: syllable count ({len(syls)}) != char count ({len(word)}) for {word} ({key})")
                continue
            bad = [s for s in syls if s not in VALID_SYLLABLES]
            if bad:
                errors.append(f"{path}:{lineno}: invalid syllable(s) {bad} in {word} ({key}) (hint: use v for ü, e.g. lve/nve)")
                continue
            if len(parts) == 3:
                try:
                    fr = int(parts[2])
                    if fr < 1 or fr > 1000000:
                        errors.append(f"{path}:{lineno}: frequency out of range (1..1000000): {fr}")
                        continue
                except ValueError:
                    errors.append(f"{path}:{lineno}: non-integer frequency: {parts[2]!r}")
                    continue
            if (word, key) in seen:
                errors.append(f"{path}:{lineno}: duplicate entry {word} ({key})")
                continue
            seen.add((word, key))
            count += 1
    return count, errors


def main(argv: list[str]) -> int:
    targets = argv[1:] or ["dicts"]
    files: list[str] = []
    for t in targets:
        if os.path.isdir(t):
            files.extend(sorted(glob.glob(os.path.join(t, "*.txt"))))
        else:
            files.append(t)
    if not files:
        print("ERROR: no dictionary files found", file=sys.stderr)
        return 1

    total_entries = 0
    all_errors: list[str] = []
    for p in files:
        cnt, errs = validate_file(p)
        total_entries += cnt
        all_errors.extend(errs)
        status = "OK" if not errs else f"FAIL ({len(errs)} errors)"
        print(f"  [{status}] {os.path.basename(p)} ({cnt} entries)")

    if all_errors:
        print("\nValidation FAILED:", file=sys.stderr)
        for e in all_errors[:50]:
            print(f"  {e}", file=sys.stderr)
        return 1
    print(f"\nPASS: {len(files)} dictionary files validated ({total_entries} total entries, 0 errors).")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
