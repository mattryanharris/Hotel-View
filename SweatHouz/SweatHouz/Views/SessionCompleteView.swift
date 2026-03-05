import SwiftUI

struct SessionCompleteView: View {
    let program: TherapyProgram
    let onDismiss: () -> Void

    @State private var animateCheckmark = false
    @State private var animateContent = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Checkmark animation
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 140, height: 140)
                        .scaleEffect(animateCheckmark ? 1.0 : 0.5)
                        .opacity(animateCheckmark ? 1.0 : 0.0)

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.orange)
                        .scaleEffect(animateCheckmark ? 1.0 : 0.3)
                        .opacity(animateCheckmark ? 1.0 : 0.0)
                }

                VStack(spacing: 8) {
                    Text("Session Complete")
                        .font(.largeTitle)
                        .fontWeight(.black)
                        .foregroundColor(.white)

                    Text("Great work finishing \(program.name)!")
                        .font(.body)
                        .foregroundColor(.gray)
                }
                .opacity(animateContent ? 1.0 : 0.0)
                .offset(y: animateContent ? 0 : 20)

                // Session stats
                VStack(spacing: 16) {
                    HStack(spacing: 24) {
                        completionStat(value: "\(program.totalDurationMinutes)", label: "Minutes", icon: "clock.fill")
                        completionStat(value: "\(program.rounds)", label: "Rounds", icon: "arrow.triangle.2.circlepath")
                    }
                    HStack(spacing: 24) {
                        completionStat(value: "\(program.saunaMinutes)", label: "Min Heat", icon: "flame.fill")
                        completionStat(value: "\(program.coldMinutes)", label: "Min Cold", icon: "snowflake")
                    }
                }
                .padding(.horizontal, 32)
                .opacity(animateContent ? 1.0 : 0.0)
                .offset(y: animateContent ? 0 : 20)

                Spacer()

                // Tips
                VStack(spacing: 8) {
                    Text("Remember to hydrate")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.7))
                    Text("Drink at least 16oz of water in the next 30 minutes")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .opacity(animateContent ? 1.0 : 0.0)

                // Done button
                Button {
                    onDismiss()
                } label: {
                    Text("Done")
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
                .opacity(animateContent ? 1.0 : 0.0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                animateCheckmark = true
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) {
                animateContent = true
            }
        }
    }

    private func completionStat(value: String, label: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
    }
}

#Preview {
    SessionCompleteView(program: .recovery) {}
}
