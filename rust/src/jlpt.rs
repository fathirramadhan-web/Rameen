use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MockSectionInput {
    pub name: String,
    pub correct: u32,
    pub total: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MockScoreRequest {
    pub level: String,
    pub duration_sec: u32,
    pub sections: Vec<MockSectionInput>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MockSectionReport {
    pub name: String,
    pub correct: u32,
    pub total: u32,
    pub accuracy_percent: u8,
    pub scaled_score: u32,
    pub max_scaled: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MockScoreReport {
    pub level: String,
    pub raw_correct: u32,
    pub raw_total: u32,
    pub scaled_score: u32,
    pub pass_threshold: u32,
    pub passed: bool,
    pub grade_badge: String,
    pub pace_sec_per_q: u32,
    pub sections: Vec<MockSectionReport>,
    pub advice: String,
}

pub fn score_mock_exam(req: &MockScoreRequest) -> MockScoreReport {
    let pass_threshold: u32 = match req.level.as_str() {
        "N5" => 80,
        "N4" => 90,
        "N3" => 95,
        "N2" => 90,
        "N1" => 100,
        _ => 80,
    };

    let mut raw_correct = 0u32;
    let mut raw_total = 0u32;
    let sec_count = req.sections.len().max(1) as u32;
    let max_per_sec = 180 / sec_count;
    let mut reports = Vec::new();
    let mut weakest_name = String::new();
    let mut weakest_acc = 101u8;

    for s in &req.sections {
        raw_correct += s.correct;
        raw_total += s.total;
        let ratio = if s.total == 0 {
            0.0
        } else {
            s.correct as f64 / s.total as f64
        };
        let acc = (ratio * 100.0).round() as u8;
        let scaled = (ratio * max_per_sec as f64).round() as u32;
        if acc < weakest_acc {
            weakest_acc = acc;
            weakest_name = s.name.clone();
        }
        reports.push(MockSectionReport {
            name: s.name.clone(),
            correct: s.correct,
            total: s.total,
            accuracy_percent: acc,
            scaled_score: scaled,
            max_scaled: max_per_sec,
        });
    }

    let scaled_score = if raw_total == 0 {
        0
    } else {
        ((raw_correct as f64 / raw_total as f64) * 180.0).round() as u32
    };
    let passed = scaled_score >= pass_threshold;
    let grade_badge = match scaled_score {
        155..=180 => "S · Master".to_string(),
        125..=154 => "A · Strong Pass".to_string(),
        x if x >= pass_threshold => "B · Pass".to_string(),
        60..=99 => "C · Almost There".to_string(),
        _ => "D · Keep Climbing".to_string(),
    };
    let pace = if raw_total == 0 {
        0
    } else {
        req.duration_sec / raw_total
    };

    let advice = if passed {
        format!(
            "Great job! You cleared the {} threshold ({}/180). Polish {} to push even higher.",
            req.level, pass_threshold, weakest_name
        )
    } else {
        format!(
            "Focus on {} ({}% accuracy) and review missed words in Library before retrying {}.",
            weakest_name, weakest_acc, req.level
        )
    };

    MockScoreReport {
        level: req.level.clone(),
        raw_correct,
        raw_total,
        scaled_score,
        pass_threshold,
        passed,
        grade_badge,
        pace_sec_per_q: pace,
        sections: reports,
        advice,
    }
}
