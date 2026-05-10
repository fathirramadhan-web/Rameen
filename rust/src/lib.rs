pub mod jlpt;
pub mod kana;
pub mod srs;
pub mod talk;

use std::ffi::{CStr, CString};
use std::os::raw::c_char;

fn str_from_ptr(ptr: *const c_char) -> String {
    if ptr.is_null() {
        return String::new();
    }
    unsafe { CStr::from_ptr(ptr).to_string_lossy().into_owned() }
}

fn ptr_from_string(s: String) -> *mut c_char {
    CString::new(s).unwrap_or_else(|_| CString::new("").unwrap()).into_raw()
}

/// Free a C string allocated by rameen_core.
#[no_mangle]
pub extern "C" fn rameen_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        unsafe {
            let _ = CString::from_raw(ptr);
        }
    }
}

/// Native core engine version string.
#[no_mangle]
pub extern "C" fn rameen_core_version() -> *mut c_char {
    ptr_from_string(format!("rameen-core {} (Rust FFI)", env!("CARGO_PKG_VERSION")))
}

/// Convert Hiragana/Katakana to Romaji.
#[no_mangle]
pub extern "C" fn rameen_kana_to_romaji(input: *const c_char) -> *mut c_char {
    let s = str_from_ptr(input);
    ptr_from_string(kana::kana_to_romaji(&s))
}

/// Convert Romaji to Hiragana.
#[no_mangle]
pub extern "C" fn rameen_romaji_to_hiragana(input: *const c_char) -> *mut c_char {
    let s = str_from_ptr(input);
    ptr_from_string(kana::romaji_to_hiragana(&s))
}

/// Fuzzy search match for Library wordbooks. Returns 1 if matched, 0 otherwise.
#[no_mangle]
pub extern "C" fn rameen_matches_query(
    query: *const c_char,
    japanese: *const c_char,
    reading: *const c_char,
    meaning: *const c_char,
) -> i32 {
    let q = str_from_ptr(query);
    let jp = str_from_ptr(japanese);
    let rd = str_from_ptr(reading);
    let mn = str_from_ptr(meaning);
    if kana::matches_japanese_query(&q, &jp, &rd, &mn) {
        1
    } else {
        0
    }
}

/// Compute SM-2 spaced repetition next state from JSON input.
#[no_mangle]
pub extern "C" fn rameen_sm2_review_json(input_json: *const c_char) -> *mut c_char {
    let raw = str_from_ptr(input_json);
    let parsed: Result<srs::SrsCardState, _> = serde_json::from_str(&raw);
    match parsed {
        Ok(card) => {
            let next = srs::compute_sm2(&card);
            ptr_from_string(serde_json::to_string(&next).unwrap_or_default())
        }
        Err(e) => ptr_from_string(format!(r#"{{"error":"{}"}}"#, e)),
    }
}

/// Score a JLPT mock test and return scaled report JSON.
#[no_mangle]
pub extern "C" fn rameen_score_mock_exam_json(input_json: *const c_char) -> *mut c_char {
    let raw = str_from_ptr(input_json);
    let parsed: Result<jlpt::MockScoreRequest, _> = serde_json::from_str(&raw);
    match parsed {
        Ok(req) => {
            let report = jlpt::score_mock_exam(&req);
            ptr_from_string(serde_json::to_string(&report).unwrap_or_default())
        }
        Err(e) => ptr_from_string(format!(r#"{{"error":"{}"}}"#, e)),
    }
}

/// Evaluate a Japanese AI Talk user turn offline in Rust and return tutor reply + scores JSON.
#[no_mangle]
pub extern "C" fn rameen_evaluate_talk_turn_json(input_json: *const c_char) -> *mut c_char {
    let raw = str_from_ptr(input_json);
    let parsed: Result<talk::TalkEvalRequest, _> = serde_json::from_str(&raw);
    match parsed {
        Ok(req) => {
            let resp = talk::evaluate_talk_turn(&req);
            ptr_from_string(serde_json::to_string(&resp).unwrap_or_default())
        }
        Err(e) => ptr_from_string(format!(r#"{{"error":"{}"}}"#, e)),
    }
}

/// Arcade XP & combo score calculator.
#[no_mangle]
pub extern "C" fn rameen_arcade_calc_points(base_points: i32, combo: i32, speed_bonus: i32) -> i32 {
    let mult = 1.0 + (combo.clamp(0, 10) as f64) * 0.15;
    ((base_points.max(0) as f64 * mult).round() as i32) + speed_bonus.max(0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_kana_romaji_roundtrip() {
        assert_eq!(kana::kana_to_romaji("らーめん"), "raamen");
        assert_eq!(kana::kana_to_romaji("きょう"), "kyou");
        assert_eq!(kana::kana_to_romaji("がっこう"), "gakkou");
        assert_eq!(kana::romaji_to_hiragana("konnichiha"), "こんにちは");
        assert_eq!(kana::romaji_to_hiragana("sensei"), "せんせい");
        assert!(kana::matches_japanese_query("taberu", "食べる", "たべる", "to eat"));
    }

    #[test]
    fn test_sm2_progression() {
        let s1 = srs::compute_sm2(&srs::SrsCardState {
            repetitions: 0,
            interval_days: 0,
            ease_factor: 2.5,
            quality: 4,
        });
        assert_eq!(s1.repetitions, 1);
        assert_eq!(s1.interval_days, 1);

        let s2 = srs::compute_sm2(&srs::SrsCardState {
            repetitions: 1,
            interval_days: 1,
            ease_factor: s1.ease_factor,
            quality: 5,
        });
        assert_eq!(s2.repetitions, 2);
        assert_eq!(s2.interval_days, 6);
    }

    #[test]
    fn test_jlpt_mock_scoring() {
        let rep = jlpt::score_mock_exam(&jlpt::MockScoreRequest {
            level: "N5".into(),
            duration_sec: 600,
            sections: vec![
                jlpt::MockSectionInput { name: "文字・語彙".into(), correct: 8, total: 10 },
                jlpt::MockSectionInput { name: "文法".into(), correct: 5, total: 8 },
            ],
        });
        assert!(rep.passed);
        assert_eq!(rep.pass_threshold, 80);
        assert_eq!(rep.raw_correct, 13);
    }

    #[test]
    fn test_talk_evaluator() {
        let resp = talk::evaluate_talk_turn(&talk::TalkEvalRequest {
            user_text: "はじめまして、ファティルです。インドネシアから来ました。".into(),
            scenario_id: "self_intro".into(),
            turn_index: 0,
            level: "N5".into(),
        });
        assert!(resp.grammar_score >= 85);
        assert_eq!(resp.completed_goal_index, Some(0));
        assert!(!resp.feedback.contains("question"));

        let chip_resp = talk::evaluate_talk_turn(&talk::TalkEvalRequest {
            user_text: "インドネシアから来ました。".into(),
            scenario_id: "self_intro".into(),
            turn_index: 0,
            level: "N5".into(),
        });
        assert!(chip_resp.feedback.contains("Excellent polite Japanese"));
        assert!(!chip_resp.feedback.contains("question"));

        let q_resp = talk::evaluate_talk_turn(&talk::TalkEvalRequest {
            user_text: "お名前は何ですか？".into(),
            scenario_id: "self_intro".into(),
            turn_index: 1,
            level: "N5".into(),
        });
        assert!(q_resp.feedback.contains("question"));
    }
}
