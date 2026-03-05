import SwiftUI

struct ProgramListView: View {
    @State private var selectedProgram: TherapyProgram?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("SWEATHOUZ")
                            .font(.system(size: 28, weight: .black, design: .default))
                            .tracking(4)
                            .foregroundColor(.white)

                        Text("Contrast Therapy Timer")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 16)

                    // Program Cards
                    VStack(spacing: 16) {
                        ForEach(TherapyProgram.allPrograms) { program in
                            ProgramCard(program: program)
                                .onTapGesture {
                                    selectedProgram = program
                                }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
            .background(Color.black)
            .navigationDestination(item: $selectedProgram) { program in
                ProgramDetailView(program: program)
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Program Card

struct ProgramCard: View {
    let program: TherapyProgram

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: program.iconName)
                    .font(.title2)
                    .foregroundColor(.orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text(program.name)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text(program.subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                Text("\(program.totalDurationMinutes) min")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.orange)
            }

            // Phase preview
            HStack(spacing: 4) {
                ForEach(program.phases) { phase in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(phaseColor(phase.type))
                        .frame(height: 6)
                }
            }

            HStack(spacing: 16) {
                Label("\(program.rounds) rounds", systemImage: "arrow.triangle.2.circlepath")
                Label("\(program.saunaMinutes)m heat", systemImage: "flame.fill")
                Label("\(program.coldMinutes)m cold", systemImage: "snowflake")
            }
            .font(.caption2)
            .foregroundColor(.gray)
        }
        .padding(16)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }

    private func phaseColor(_ type: PhaseType) -> Color {
        switch type {
        case .sauna: return Color(red: 0.9, green: 0.25, blue: 0.2)
        case .coldPlunge: return Color(red: 0.15, green: 0.55, blue: 0.85)
        case .rest: return Color(red: 0.3, green: 0.75, blue: 0.45)
        case .warmUp: return Color(red: 0.95, green: 0.6, blue: 0.2)
        }
    }
}

// MARK: - Identifiable conformance for navigation

extension TherapyProgram: @retroactive Hashable {
    static func == (lhs: TherapyProgram, rhs: TherapyProgram) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

#Preview {
    ProgramListView()
}
