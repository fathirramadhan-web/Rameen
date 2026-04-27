use serde::{Deserialize, Serialize};

/// SM-2 Spaced Repetition Scheduler for vocabulary & kanji review.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SrsCardState {
    pub repetitions: u32,
    pub interval_days: u32,
    pub ease_factor: f64,
    /// quality: 0 (again), 3 (hard), 4 (good), 5 (easy)
    pub quality: u8,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SrsNextState {
    pub repetitions: u32,
    pub interval_days: u32,
    pub ease_factor: f64,
    pub mastery_percent: u8,
    pub next_label: String,
}

pub fn compute_sm2(input: &SrsCardState) -> SrsNextState {
    let q = input.quality.min(5) as f64;
    let mut ef = input.ease_factor + (0.1 - (5.0 - q) * (0.08 + (5.0 - q) * 0.02));
    if ef < 1.3 {
        ef = 1.3;
    }

    let (reps, interval) = if input.quality < 3 {
        (0, 1)
    } else {
        let next_reps = input.repetitions + 1;
        let next_interval = match next_reps {
            1 => 1,
            2 => 6,
            _ => ((input.interval_days.max(1) as f64) * ef).round() as u32,
        };
        (next_reps, next_interval.max(1))
    };

    let mastery = ((reps.min(6) as f64 / 6.0) * 100.0).round() as u8;
    let next_label = if interval == 1 {
        "Tomorrow".to_string()
    } else if interval < 30 {
        format!("In {} days", interval)
    } else {
        format!("In {} mo", (interval as f64 / 30.0).round() as u32)
    };

    SrsNextState {
        repetitions: reps,
        interval_days: interval,
        ease_factor: (ef * 100.0).round() / 100.0,
        mastery_percent: mastery,
        next_label,
    }
}
