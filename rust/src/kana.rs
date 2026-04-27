/// Japanese Hiragana/Katakana <-> Romaji transliteration and script analyzer.

const HIRAGANA_TO_ROMAJI: &[(&str, &str)] = &[
    // Digraphs (yoon) first
    ("きゃ", "kya"), ("きゅ", "kyu"), ("きょ", "kyo"),
    ("しゃ", "sha"), ("しゅ", "shu"), ("しょ", "sho"),
    ("ちゃ", "cha"), ("ちゅ", "chu"), ("ちょ", "cho"),
    ("にゃ", "nya"), ("にゅ", "nyu"), ("にょ", "nyo"),
    ("ひゃ", "hya"), ("ひゅ", "hyu"), ("ひょ", "hyo"),
    ("みゃ", "mya"), ("みゅ", "myu"), ("みょ", "myo"),
    ("りゃ", "rya"), ("りゅ", "ryu"), ("りょ", "ryo"),
    ("ぎゃ", "gya"), ("ぎゅ", "gyu"), ("ぎょ", "gyo"),
    ("じゃ", "ja"),  ("じゅ", "ju"),  ("じょ", "jo"),
    ("びゃ", "bya"), ("びゅ", "byu"), ("びょ", "byo"),
    ("ぴゃ", "pya"), ("ぴゅ", "pyu"), ("ぴょ", "pyo"),
    // Basic & dakuten
    ("あ", "a"),   ("い", "i"),   ("う", "u"),   ("え", "e"),   ("お", "o"),
    ("か", "ka"),  ("き", "ki"),  ("く", "ku"),  ("け", "ke"),  ("こ", "ko"),
    ("さ", "sa"),  ("し", "shi"), ("す", "su"),  ("せ", "se"),  ("そ", "so"),
    ("た", "ta"),  ("ち", "chi"), ("つ", "tsu"), ("て", "te"),  ("と", "to"),
    ("な", "na"),  ("に", "ni"),  ("ぬ", "nu"),  ("ね", "ne"),  ("の", "no"),
    ("は", "ha"),  ("ひ", "hi"),  ("ふ", "fu"),  ("へ", "he"),  ("ほ", "ho"),
    ("ま", "ma"),  ("み", "mi"),  ("む", "mu"),  ("め", "me"),  ("も", "mo"),
    ("や", "ya"),  ("ゆ", "yu"),  ("よ", "yo"),
    ("ら", "ra"),  ("り", "ri"),  ("る", "ru"),  ("れ", "re"),  ("ろ", "ro"),
    ("わ", "wa"),  ("を", "wo"),  ("ん", "n"),
    ("が", "ga"),  ("ぎ", "gi"),  ("ぐ", "gu"),  ("げ", "ge"),  ("ご", "go"),
    ("ざ", "za"),  ("じ", "ji"),  ("ず", "zu"),  ("ぜ", "ze"),  ("ぞ", "zo"),
    ("だ", "da"),  ("ぢ", "ji"),  ("づ", "zu"),  ("で", "de"),  ("ど", "do"),
    ("ば", "ba"),  ("び", "bi"),  ("ぶ", "bu"),  ("べ", "be"),  ("ぼ", "bo"),
    ("ぱ", "pa"),  ("ぴ", "pi"),  ("ぷ", "pu"),  ("ぺ", "pe"),  ("ぽ", "po"),
];

pub fn katakana_to_hiragana(input: &str) -> String {
    input
        .chars()
        .map(|c| {
            let code = c as u32;
            if (0x30A1..=0x30F6).contains(&code) {
                char::from_u32(code - 0x60).unwrap_or(c)
            } else {
                c
            }
        })
        .collect()
}

pub fn kana_to_romaji(input: &str) -> String {
    let hira = katakana_to_hiragana(input);
    let chars: Vec<char> = hira.chars().collect();
    let mut out = String::new();
    let mut i = 0;

    while i < chars.len() {
        // Sokuon (small tsu) doubles next consonant
        if chars[i] == 'っ' && i + 1 < chars.len() {
            let next_str: String = chars[i + 1..].iter().take(2).collect();
            let mut doubled = None;
            for (k, r) in HIRAGANA_TO_ROMAJI {
                if next_str.starts_with(k) {
                    doubled = r.chars().next();
                    break;
                }
            }
            if let Some(c) = doubled {
                out.push(c);
            }
            i += 1;
            continue;
        }

        // Long vowel mark
        if chars[i] == 'ー' {
            if let Some(last) = out.chars().last() {
                out.push(last);
            }
            i += 1;
            continue;
        }

        let mut matched = false;
        if i + 1 < chars.len() {
            let pair: String = chars[i..=i + 1].iter().collect();
            for (k, r) in HIRAGANA_TO_ROMAJI {
                if *k == pair {
                    out.push_str(r);
                    i += 2;
                    matched = true;
                    break;
                }
            }
        }
        if matched {
            continue;
        }

        let single = chars[i].to_string();
        for (k, r) in HIRAGANA_TO_ROMAJI {
            if *k == single {
                out.push_str(r);
                matched = true;
                break;
            }
        }
        if !matched {
            out.push(chars[i]);
        }
        i += 1;
    }

    out
}

pub fn romaji_to_hiragana(input: &str) -> String {
    let s = input.to_lowercase();
    let bytes = s.as_bytes();
    let mut out = String::new();
    let mut i = 0;

    let mut table: Vec<(&str, &str)> = HIRAGANA_TO_ROMAJI
        .iter()
        .map(|(k, r)| (*r, *k))
        .collect();
    table.push(("si", "し"));
    table.push(("ti", "ち"));
    table.push(("tu", "つ"));
    table.push(("hu", "ふ"));
    table.push(("nn", "ん"));
    table.sort_by(|a, b| b.0.len().cmp(&a.0.len()));

    while i < bytes.len() {
        // Double consonant -> っ
        if i + 1 < bytes.len()
            && bytes[i] == bytes[i + 1]
            && bytes[i].is_ascii_alphabetic()
            && !matches!(bytes[i], b'a' | b'i' | b'u' | b'e' | b'o' | b'n')
        {
            out.push('っ');
            i += 1;
            continue;
        }

        let rest = &s[i..];
        let mut matched = false;
        for (rom, kana) in &table {
            if rest.starts_with(rom) {
                // Handle "nn" before a vowel (e.g. "konnichiha" -> こん + に + ち + は):
                // consume a single 'n' as ん so the second 'n' pairs with the vowel.
                if *rom == "nn" && rest.len() > 2 {
                    let after = rest.as_bytes()[2];
                    if matches!(after, b'a' | b'i' | b'u' | b'e' | b'o' | b'y') {
                        out.push('ん');
                        i += 1;
                        matched = true;
                        break;
                    }
                }
                // Don't prematurely convert single 'n' before a vowel or 'y'
                if *rom == "n" && rest.len() > 1 {
                    let next = rest.as_bytes()[1];
                    if matches!(next, b'a' | b'i' | b'u' | b'e' | b'o' | b'y') {
                        continue;
                    }
                }
                out.push_str(kana);
                i += rom.len();
                matched = true;
                break;
            }
        }
        if !matched {
            if let Some(ch) = rest.chars().next() {
                out.push(ch);
                i += ch.len_utf8();
            } else {
                break;
            }
        }
    }
    out
}

pub fn japanese_script_ratio(text: &str) -> f64 {
    let mut total = 0usize;
    let mut jp = 0usize;
    for c in text.chars() {
        if c.is_whitespace() {
            continue;
        }
        total += 1;
        let u = c as u32;
        let is_jp = (0x3040..=0x309F).contains(&u) // Hiragana
            || (0x30A0..=0x30FF).contains(&u)      // Katakana
            || (0x4E00..=0x9FFF).contains(&u)      // Kanji
            || (0x3000..=0x303F).contains(&u);     // CJK punctuation
        if is_jp {
            jp += 1;
        }
    }
    if total == 0 {
        0.0
    } else {
        jp as f64 / total as f64
    }
}

/// Fuzzy search match across Japanese, reading, romaji, and English/Indonesian meaning.
pub fn matches_japanese_query(query: &str, japanese: &str, reading: &str, meaning: &str) -> bool {
    let q = query.trim().to_lowercase();
    if q.is_empty() {
        return true;
    }
    let q_hira = romaji_to_hiragana(&q);
    let reading_romaji = kana_to_romaji(reading).to_lowercase();
    let jp_hira = katakana_to_hiragana(japanese);

    japanese.to_lowercase().contains(&q)
        || reading.to_lowercase().contains(&q)
        || meaning.to_lowercase().contains(&q)
        || reading_romaji.contains(&q)
        || jp_hira.contains(&q_hira)
        || reading.contains(&q_hira)
}
