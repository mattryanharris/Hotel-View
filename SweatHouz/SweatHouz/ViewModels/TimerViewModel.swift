import Foundation
import SwiftUI
import Combine

@MainActor
class TimerViewModel: ObservableObject {

    // MARK: - Published State

    @Published var program: TherapyProgram
    @Published var currentPhaseIndex: Int = 0
    @Published var secondsRemaining: Int = 0
    @Published var totalElapsed: Int = 0
    @Published var isRunning: Bool = false
    @Published var isPaused: Bool = false
    @Published var isComplete: Bool = false

    // MARK: - Private

    private var timer: Timer?

    // MARK: - Computed

    var currentPhase: SessionPhase {
        program.phases[currentPhaseIndex]
    }

    var progress: Double {
        let total = currentPhase.durationSeconds
        guard total > 0 else { return 0 }
        return Double(total - secondsRemaining) / Double(total)
    }

    var overallProgress: Double {
        let total = program.totalDurationSeconds
        guard total > 0 else { return 0 }
        return Double(totalElapsed) / Double(total)
    }

    var formattedTime: String {
        let mins = secondsRemaining / 60
        let secs = secondsRemaining % 60
        return String(format: "%d:%02d", mins, secs)
    }

    var formattedTotalRemaining: String {
        let remaining = program.totalDurationSeconds - totalElapsed
        let mins = max(0, remaining) / 60
        return "\(mins) min left"
    }

    var phaseLabel: String {
        "\(currentPhaseIndex + 1) of \(program.phases.count)"
    }

    var currentPhaseColor: Color {
        switch currentPhase.type {
        case .sauna: return Color(red: 0.9, green: 0.25, blue: 0.2)
        case .coldPlunge: return Color(red: 0.15, green: 0.55, blue: 0.85)
        case .rest: return Color(red: 0.3, green: 0.75, blue: 0.45)
        case .warmUp: return Color(red: 0.95, green: 0.6, blue: 0.2)
        }
    }

    var currentPhaseBackgroundColor: Color {
        switch currentPhase.type {
        case .sauna: return Color(red: 0.15, green: 0.05, blue: 0.03)
        case .coldPlunge: return Color(red: 0.03, green: 0.08, blue: 0.18)
        case .rest: return Color(red: 0.05, green: 0.12, blue: 0.06)
        case .warmUp: return Color(red: 0.15, green: 0.1, blue: 0.03)
        }
    }

    // MARK: - Init

    init(program: TherapyProgram) {
        self.program = program
        self.secondsRemaining = program.phases.first?.durationSeconds ?? 0
    }

    // MARK: - Controls

    func start() {
        isRunning = true
        isPaused = false
        startTimer()
    }

    func pause() {
        isPaused = true
        stopTimer()
    }

    func resume() {
        isPaused = false
        startTimer()
    }

    func skipPhase() {
        advanceToNextPhase()
    }

    func reset() {
        stopTimer()
        currentPhaseIndex = 0
        secondsRemaining = program.phases.first?.durationSeconds ?? 0
        totalElapsed = 0
        isRunning = false
        isPaused = false
        isComplete = false
    }

    // MARK: - Timer Logic

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard secondsRemaining > 0 else {
            advanceToNextPhase()
            return
        }
        secondsRemaining -= 1
        totalElapsed += 1

        // Haptic at phase transitions
        if secondsRemaining == 0 {
            triggerHaptic()
        }
        // Warning haptic at 10 seconds
        if secondsRemaining == 10 {
            triggerWarningHaptic()
        }
    }

    private func advanceToNextPhase() {
        // Account for any remaining seconds in elapsed
        let leftover = secondsRemaining
        totalElapsed += leftover

        let nextIndex = currentPhaseIndex + 1
        if nextIndex < program.phases.count {
            currentPhaseIndex = nextIndex
            secondsRemaining = currentPhase.durationSeconds
            triggerHaptic()
        } else {
            // Session complete
            stopTimer()
            isRunning = false
            isComplete = true
            triggerCompletionHaptic()
        }
    }

    private func triggerHaptic() {
        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #endif
    }

    private func triggerWarningHaptic() {
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        #endif
    }

    private func triggerCompletionHaptic() {
        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #endif
    }

    deinit {
        timer?.invalidate()
    }
}
