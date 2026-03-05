import SwiftUI

struct ProgramDetailView: View {
    let program: TherapyProgram
    @State private var startSession = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Image(systemName: program.iconName)
                        .font(.system(size: 48))
                        .foregroundColor(.orange)

                    Text(program.name)
                        .font(.largeTitle)
                        .fontWeight(.black)
                        .foregroundColor(.white)

                    Text(program.subtitle)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 20)

                // Stats
                HStack(spacing: 24) {
                    StatBadge(value: "\(program.totalDurationMinutes)", label: "Minutes", icon: "clock.fill")
                    StatBadge(value: "\(program.rounds)", label: "Rounds", icon: "arrow.triangle.2.circlepath")
                    StatBadge(value: "\(program.phases.count)", label: "Phases", icon: "list.bullet")
                }
                .padding(.horizontal)

                // Description
                Text(program.description)
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                // Phase List
                VStack(alignment: .leading, spacing: 0) {
                    Text("SESSION PHASES")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .tracking(1)
                        .padding(.horizontal)
                        .padding(.bottom, 12)

                    ForEach(Array(program.phases.enumerated()), id: \.element.id) { index, phase in
                        PhaseRow(index: index + 1, phase: phase)
                    }
                }

                // Start Button
                Button {
                    startSession = true
                } label: {
                    Text("Start Session")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.orange)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .background(Color.black)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $startSession) {
            ActiveSessionView(program: program)
        }
    }
}

// MARK: - Stat Badge

struct StatBadge: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.orange)
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
    }
}

// MARK: - Phase Row

struct PhaseRow: View {
    let index: Int
    let phase: SessionPhase

    var body: some View {
        HStack(spacing: 12) {
            // Phase type indicator
            Circle()
                .fill(phaseColor)
                .frame(width: 10, height: 10)

            Text("\(index)")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(phase.type.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)

                Text(phase.instruction)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }

            Spacer()

            Text("\(phase.durationMinutes) min")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }

    private var phaseColor: Color {
        switch phase.type {
        case .sauna: return Color(red: 0.9, green: 0.25, blue: 0.2)
        case .coldPlunge: return Color(red: 0.15, green: 0.55, blue: 0.85)
        case .rest: return Color(red: 0.3, green: 0.75, blue: 0.45)
        case .warmUp: return Color(red: 0.95, green: 0.6, blue: 0.2)
        }
    }
}

#Preview {
    NavigationStack {
        ProgramDetailView(program: .recovery)
    }
}
