import SwiftUI

@MainActor
struct OnboardingView: View {
    let onDone: () -> Void
    @State private var step = 0

    private let steps: [(title: String, body: String)] = [
        (
            "Wrangle Your Scroll",
            "DoomWrangler helps you limit doomscrolling by monitoring selected apps and giving you playful cowboy nudges."
        ),
        (
            "Pick What To Monitor",
            "In Settings, choose social apps or other distractions. Set your daily goal and DoomWrangler tracks your progress."
        ),
        (
            "Turn Limits Into Rewards",
            "When you hit limits, you'll get alerts, western animations, and ranch rewards to reinforce healthier screen habits."
        )
    ]

    var body: some View {
        ZStack {
            WesternBackgroundGenerator()
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer()

                MicroCowboyView(pixelSize: 14)
                    .padding(.bottom, 4)

                Text(steps[step].title)
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text(steps[step].body)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                HStack(spacing: 8) {
                    ForEach(0..<steps.count, id: \.self) { index in
                        Circle()
                            .fill(index == step ? Color(hex: "CD853F") : .white.opacity(0.35))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 4)

                Spacer()

                HStack(spacing: 10) {
                    if step > 0 {
                        Button("Back") {
                            step -= 1
                        }
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .background(Color.black.opacity(0.35))
                        .cornerRadius(10)
                    }

                    Button(step == steps.count - 1 ? "Start Wranglin'" : "Next") {
                        if step == steps.count - 1 {
                            onDone()
                        } else {
                            step += 1
                        }
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 18)
                    .background(Color(hex: "8B4513"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "CD853F"), lineWidth: 2)
                    )
                    .cornerRadius(10)
                }
                .padding(.bottom, 28)
            }
            .padding(.horizontal, 14)
        }
    }
}

@MainActor
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(onDone: {})
    }
}
