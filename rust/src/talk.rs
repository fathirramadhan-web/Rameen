use serde::{Deserialize, Serialize};
use crate::kana::{japanese_script_ratio, romaji_to_hiragana};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TalkEvalRequest {
    pub user_text: String,
    pub scenario_id: String,
    pub turn_index: usize,
    pub level: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TalkEvalResponse {
    pub normalized_japanese: String,
    pub accuracy_score: u8,
    pub grammar_score: u8,
    pub naturalness_score: u8,
    pub feedback: String,
    pub tutor_reply_jp: String,
    pub tutor_reply_en: String,
    pub completed_goal_index: Option<usize>,
}

pub fn evaluate_talk_turn(req: &TalkEvalRequest) -> TalkEvalResponse {
    let trimmed = req.user_text.trim();
    let ratio = japanese_script_ratio(trimmed);
    let normalized = if ratio < 0.25 && !trimmed.is_empty() {
        romaji_to_hiragana(trimmed)
    } else {
        trimmed.to_string()
    };

    let has_polite = normalized.contains("です")
        || normalized.contains("ます")
        || normalized.contains("ました")
        || normalized.contains("ません")
        || normalized.contains("でした")
        || normalized.contains("ください")
        || normalized.contains("お願いします")
        || normalized.contains("ありがとう");
    let has_particle = normalized.contains('は')
        || normalized.contains('が')
        || normalized.contains('を')
        || normalized.contains('に')
        || normalized.contains('で')
        || normalized.contains('の')
        || normalized.contains("から")
        || normalized.contains("まで");
    let has_question = normalized.ends_with('か')
        || normalized.ends_with("か。")
        || normalized.ends_with("か？")
        || normalized.ends_with("か?")
        || normalized.contains('？')
        || normalized.contains('?');

    let mut accuracy: i32 = 72;
    let mut grammar: i32 = 70;
    let mut natural: i32 = 74;

    if ratio >= 0.5 {
        accuracy += 14;
    }
    if has_polite {
        grammar += 15;
        natural += 12;
    }
    if has_particle {
        grammar += 10;
        accuracy += 8;
    }
    if normalized.chars().count() >= 6 {
        natural += 8;
    }

    let accuracy = accuracy.clamp(55, 99) as u8;
    let grammar = grammar.clamp(55, 99) as u8;
    let naturalness = natural.clamp(55, 99) as u8;

    let feedback = if !has_polite {
        "Tip: Add です or ます at the end to sound polite and natural in JLPT conversations."
            .to_string()
    } else if !has_particle {
        "Nice politeness! Try connecting nouns with particles like は, を, or に.".to_string()
    } else if has_question {
        "Great polite question! Your particle usage and sentence flow look natural.".to_string()
    } else {
        "Excellent polite Japanese! Your sentence structure and particles read naturally.".to_string()
    };

    let (reply_jp, reply_en) = match (req.scenario_id.as_str(), req.turn_index % 3) {
        ("self_intro", 0) => (
            "はじめまして！お名前と出身を教えてくれてありがとう。趣味は何ですか？",
            "Nice to meet you! Thanks for sharing your name and hometown. What are your hobbies?",
        ),
        ("self_intro", 1) => (
            "すてきな趣味ですね！日本で行ってみたい場所はありますか？私にも何でも質問してくださいね。",
            "What a great hobby! Is there anywhere in Japan you want to visit? Feel free to ask me anything too.",
        ),
        ("self_intro", _) => (
            "ありがとうございます！私は東京のラーメン屋をめぐるのが好きです。また一緒に話しましょう！",
            "Thank you! I love exploring ramen shops in Tokyo. Let's talk again soon!",
        ),
        ("restaurant", 0) => (
            "いらっしゃいませ！ご注文はお決まりですか？おすすめは醤油ラーメンです。",
            "Welcome! Have you decided on your order? Our recommendation is Shoyu Ramen.",
        ),
        ("restaurant", 1) => (
            "かしこまりました！お飲み物はいかがですか？お水は無料です。",
            "Certainly! Would you like a drink? Water is complimentary.",
        ),
        ("restaurant", _) => (
            "ありがとうございます。お会計は1,200円になります。またお越しください！",
            "Thank you. Your total is 1,200 yen. Please visit us again!",
        ),
        ("shopping", 0) => (
            "いらっしゃいませ！何かお探しですか？サイズや色も選べますよ。",
            "Welcome! Are you looking for something? You can choose sizes and colors too.",
        ),
        ("shopping", 1) => (
            "こちらですね。3,500円です。試着もできますよ！",
            "This one right here. It's 3,500 yen. You can try it on too!",
        ),
        ("shopping", _) => (
            "ありがとうございます！袋にお入れしますね。カードも使えますよ。",
            "Thank you! I'll put it in a bag for you. We accept cards too.",
        ),
        ("directions", 0) => (
            "駅ですね！この道をまっすぐ行って、二つ目の角を右に曲がってください。",
            "The station! Go straight down this road and turn right at the second corner.",
        ),
        ("directions", _) => (
            "歩いて5分くらいですよ。気をつけて行ってくださいね！",
            "It's about a 5-minute walk. Have a safe trip!",
        ),
        _ => (
            "なるほど、いいですね！もう少し詳しく教えてくれますか？",
            "I see, that sounds great! Could you tell me a bit more?",
        ),
    };

    let completed_goal_index = if req.turn_index < 3 {
        Some(req.turn_index)
    } else {
        None
    };

    TalkEvalResponse {
        normalized_japanese: normalized,
        accuracy_score: accuracy,
        grammar_score: grammar,
        naturalness_score: naturalness,
        feedback,
        tutor_reply_jp: reply_jp.to_string(),
        tutor_reply_en: reply_en.to_string(),
        completed_goal_index,
    }
}
