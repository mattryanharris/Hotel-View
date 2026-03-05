import Foundation

// MARK: - Phase Type

enum PhaseType: String, Codable {
    case sauna = "Sauna"
    case coldPlunge = "Cold Plunge"
    case rest = "Rest"
    case warmUp = "Warm Up"

    var emoji: String {
        switch self {
        case .sauna: return "🔥"
        case .coldPlunge: return "🧊"
        case .rest: return "😮‍💨"
        case .warmUp: return "🫁"
        }
    }

    var colorName: String {
        switch self {
        case .sauna: return "SaunaRed"
        case .coldPlunge: return "PlungeBlue"
        case .rest: return "RestGreen"
        case .warmUp: return "WarmUpOrange"
        }
    }
}

// MARK: - Session Phase

struct SessionPhase: Identifiable, Codable {
    let id: UUID
    let type: PhaseType
    let durationSeconds: Int
    let instruction: String

    init(type: PhaseType, durationSeconds: Int, instruction: String) {
        self.id = UUID()
        self.type = type
        self.durationSeconds = durationSeconds
        self.instruction = instruction
    }

    var durationMinutes: Int { durationSeconds / 60 }
}

// MARK: - Therapy Program

struct TherapyProgram: Identifiable {
    let id: UUID
    let name: String
    let subtitle: String
    let description: String
    let iconName: String
    let phases: [SessionPhase]

    init(name: String, subtitle: String, description: String, iconName: String, phases: [SessionPhase]) {
        self.id = UUID()
        self.name = name
        self.subtitle = subtitle
        self.description = description
        self.iconName = iconName
        self.phases = phases
    }

    var totalDurationSeconds: Int {
        phases.reduce(0) { $0 + $1.durationSeconds }
    }

    var totalDurationMinutes: Int { totalDurationSeconds / 60 }

    var saunaMinutes: Int {
        phases.filter { $0.type == .sauna }.reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var coldMinutes: Int {
        phases.filter { $0.type == .coldPlunge }.reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var rounds: Int {
        phases.filter { $0.type == .sauna }.count
    }
}

// MARK: - Built-in Programs

extension TherapyProgram {
    static let allPrograms: [TherapyProgram] = [
        recovery,
        heartHealth,
        stressRelief,
        athletePrep,
        beginnerIntro
    ]

    /// Recovery — longer cold exposure, moderate sauna
    static let recovery = TherapyProgram(
        name: "Recovery",
        subtitle: "Reduce Inflammation & Soreness",
        description: "Optimized for post-workout recovery with extended cold plunge phases to reduce inflammation and promote muscle repair.",
        iconName: "figure.cooldown",
        phases: [
            SessionPhase(type: .warmUp, durationSeconds: 180, instruction: "Hydrate and stretch lightly. Prepare your body."),
            SessionPhase(type: .sauna, durationSeconds: 600, instruction: "Relax in the sauna. Focus on deep breathing."),
            SessionPhase(type: .coldPlunge, durationSeconds: 180, instruction: "Submerge to your shoulders. Breathe slowly through the shock."),
            SessionPhase(type: .rest, durationSeconds: 120, instruction: "Rest and let your heart rate normalize."),
            SessionPhase(type: .sauna, durationSeconds: 600, instruction: "Back in the sauna. Let the heat loosen your muscles."),
            SessionPhase(type: .coldPlunge, durationSeconds: 180, instruction: "Cold plunge again. You've got this."),
            SessionPhase(type: .rest, durationSeconds: 120, instruction: "Rest. Hydrate if needed."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Final sauna round. Enjoy the warmth."),
            SessionPhase(type: .coldPlunge, durationSeconds: 120, instruction: "Final cold plunge. Finish strong."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Cool down. Hydrate and stretch gently.")
        ]
    )

    /// Heart Health — moderate contrast, steady rhythm
    static let heartHealth = TherapyProgram(
        name: "Heart Health",
        subtitle: "Cardiovascular Conditioning",
        description: "Steady contrast cycles designed to improve circulation, lower blood pressure, and train your cardiovascular system.",
        iconName: "heart.fill",
        phases: [
            SessionPhase(type: .warmUp, durationSeconds: 180, instruction: "Hydrate well. Take a few deep breaths."),
            SessionPhase(type: .sauna, durationSeconds: 720, instruction: "Sauna session. Keep breathing steady and deep."),
            SessionPhase(type: .coldPlunge, durationSeconds: 120, instruction: "Cold plunge. Focus on slow, controlled exhales."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Rest and feel your circulation improve."),
            SessionPhase(type: .sauna, durationSeconds: 720, instruction: "Second sauna round. Stay relaxed."),
            SessionPhase(type: .coldPlunge, durationSeconds: 120, instruction: "Cold plunge. Embrace the contrast."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Final rest. Notice how your body feels."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Gentle closing sauna. Wind down."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Cool down slowly. Hydrate.")
        ]
    )

    /// Stress Relief — longer sauna, gentle cold
    static let stressRelief = TherapyProgram(
        name: "Stress Relief",
        subtitle: "Calm Your Nervous System",
        description: "Extended sauna time with shorter cold exposure. Designed to activate your parasympathetic nervous system and melt away stress.",
        iconName: "brain.head.profile.fill",
        phases: [
            SessionPhase(type: .warmUp, durationSeconds: 180, instruction: "Close your eyes. Breathe in for 4, out for 6."),
            SessionPhase(type: .sauna, durationSeconds: 900, instruction: "Long sauna. Let the heat dissolve tension. Practice box breathing."),
            SessionPhase(type: .coldPlunge, durationSeconds: 60, instruction: "Brief cold plunge. Quick reset."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Rest. Feel the endorphin release."),
            SessionPhase(type: .sauna, durationSeconds: 900, instruction: "Second long sauna. Let go of everything."),
            SessionPhase(type: .coldPlunge, durationSeconds: 60, instruction: "Quick cold plunge. Almost done."),
            SessionPhase(type: .rest, durationSeconds: 300, instruction: "Extended cool down. You earned this. Hydrate and relax.")
        ]
    )

    /// Athlete Prep — aggressive contrast
    static let athletePrep = TherapyProgram(
        name: "Athlete Prep",
        subtitle: "Prime for Performance",
        description: "Aggressive contrast therapy to activate your nervous system, increase blood flow, and prime your body for peak performance.",
        iconName: "figure.run",
        phases: [
            SessionPhase(type: .warmUp, durationSeconds: 120, instruction: "Dynamic stretching. Get your blood moving."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Heat up. Visualize your performance."),
            SessionPhase(type: .coldPlunge, durationSeconds: 180, instruction: "Full cold plunge. Wake up every nerve."),
            SessionPhase(type: .rest, durationSeconds: 60, instruction: "Quick transition."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Back in. Push your heat tolerance."),
            SessionPhase(type: .coldPlunge, durationSeconds: 180, instruction: "Cold plunge. Stay controlled."),
            SessionPhase(type: .rest, durationSeconds: 60, instruction: "Quick transition."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Final heat round. You're almost game-ready."),
            SessionPhase(type: .coldPlunge, durationSeconds: 180, instruction: "Last plunge. Finish with intensity."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Cool down. You're primed and ready.")
        ]
    )

    /// Beginner — gentle intro to contrast therapy
    static let beginnerIntro = TherapyProgram(
        name: "First Timer",
        subtitle: "Gentle Introduction",
        description: "A beginner-friendly session with shorter cycles and longer rest periods. Perfect for your first contrast therapy experience.",
        iconName: "sparkles",
        phases: [
            SessionPhase(type: .warmUp, durationSeconds: 300, instruction: "Take your time. Hydrate. Get comfortable with the space."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Ease into the sauna. Leave if you feel dizzy at any point."),
            SessionPhase(type: .rest, durationSeconds: 120, instruction: "Rest and cool down naturally before the cold."),
            SessionPhase(type: .coldPlunge, durationSeconds: 60, instruction: "Try the cold plunge — even 30 seconds counts. You can do it."),
            SessionPhase(type: .rest, durationSeconds: 180, instruction: "Great job! Rest and hydrate."),
            SessionPhase(type: .sauna, durationSeconds: 480, instruction: "Second sauna round. You know what to expect now."),
            SessionPhase(type: .coldPlunge, durationSeconds: 60, instruction: "One more cold plunge. Breathe through it."),
            SessionPhase(type: .rest, durationSeconds: 300, instruction: "All done! Rest, hydrate, and be proud of yourself.")
        ]
    )
}
