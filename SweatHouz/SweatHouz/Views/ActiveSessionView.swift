import SwiftUI

struct ActiveSessionView: View {
    let program: TherapyProgram
    @StateObject private var vm: TimerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showQuitConfirm = false

    init(program: TherapyProgram) {
        self.program = program
        self._vm = StateObject(wrappedValue: TimerViewModel(program: program))
    }

    var body: some View {
        Group {
            if vm.isComplete {
                SessionCompleteView(program: program) {
                    dismiss()
                }
            } else {
                timerView
            }
        }
        .onAppear {
            vm.start()
        }
    }

    // MARK: - Timer View

    private var timerView: some View {
        ZStack {
            // Animated background
            vm.currentPhaseBackgroundColor
                .animation(.easeInOut(duration: 0.8), value: vm.currentPhaseIndex)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                topBar
                    .padding(.top, 8)

                Spacer()

                // Phase info
                phaseInfo

                Spacer()

                // Timer ring
                timerRing
                    .padding(.bottom, 20)

                // Instruction
                Text(vm.currentPhase.instruction)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .frame(height: 60)

                Spacer()

                // Controls
                controls
                    .padding(.bottom, 16)

                // Phase dots
                phaseDots
                    .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.dark)
        .alert("End Session?", isPresented: $showQuitConfirm) {
            Button("Keep Going", role: .cancel) {}
            Button("End Session", role: .destructive) {
                dismiss()
            }
        } message: {
            Text("Your progress will be lost.")
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button {
                showQuitConfirm = true
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            VStack(spacing: 2) {
                Text(program.name.uppercased())
                    .font(.caption2)
                    .fontWeight(.bold)
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))

                Text(vm.formattedTotalRemaining)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.4))
            }

            Spacer()

            // Overall progress
            Text("Phase \(vm.phaseLabel)")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Phase Info

    private var phaseInfo: some View {
        VStack(spacing: 8) {
            Text(vm.currentPhase.type.emoji)
                .font(.system(size: 44))

            Text(vm.currentPhase.type.rawValue)
                .font(.title)
                .fontWeight(.black)
                .foregroundColor(.white)
        }
    }

    // MARK: - Timer Ring

    private var timerRing: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 12)
                .frame(width: 220, height: 220)

            // Progress ring
            Circle()
                .trim(from: 0, to: vm.progress)
                .stroke(
                    vm.currentPhaseColor,
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: vm.progress)

            // Time display
            VStack(spacing: 4) {
                Text(vm.formattedTime)
                    .font(.system(size: 56, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .contentTransition(.numericText())
            }
        }
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 40) {
            // Skip phase
            Button {
                vm.skipPhase()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "forward.fill")
                        .font(.title3)
                    Text("Skip")
                        .font(.caption2)
                }
                .foregroundColor(.white.opacity(0.7))
            }

            // Play/Pause
            Button {
                if vm.isPaused {
                    vm.resume()
                } else {
                    vm.pause()
                }
            } label: {
                Image(systemName: vm.isPaused ? "play.circle.fill" : "pause.circle.fill")
                    .font(.system(size: 72))
                    .foregroundColor(.white)
            }

            // Skip phase (forward)
            Button {
                vm.skipPhase()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "forward.end.fill")
                        .font(.title3)
                    Text("Next")
                        .font(.caption2)
                }
                .foregroundColor(.white.opacity(0.7))
            }
        }
    }

    // MARK: - Phase Dots

    private var phaseDots: some View {
        HStack(spacing: 6) {
            ForEach(Array(program.phases.enumerated()), id: \.element.id) { index, phase in
                Circle()
                    .fill(index < vm.currentPhaseIndex ? Color.white.opacity(0.5) :
                            index == vm.currentPhaseIndex ? vm.currentPhaseColor : Color.white.opacity(0.15))
                    .frame(width: index == vm.currentPhaseIndex ? 10 : 6,
                           height: index == vm.currentPhaseIndex ? 10 : 6)
                    .animation(.easeInOut, value: vm.currentPhaseIndex)
            }
        }
    }
}

#Preview {
    ActiveSessionView(program: .recovery)
}
