import SwiftUI

struct ProgressRingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let progress: Double
    let gradientColors: [Color]
    let lineWidth: CGFloat
    let size: CGFloat

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(
                    gradientColors.first?.opacity(0.15) ?? Color.gray.opacity(0.15),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)

            // Progress ring
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: gradientColors),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))

            // Glow dot at the end
            if animatedProgress > 0.01 {
                Circle()
                    .fill(gradientColors.last ?? .blue)
                    .frame(width: lineWidth * 1.4, height: lineWidth * 1.4)
                    .shadow(color: (gradientColors.last ?? .blue).opacity(0.6), radius: 6)
                    .offset(y: -size / 2)
                    .rotationEffect(.degrees(animatedProgress * 360))
            }
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.6)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(reduceMotion ? nil : .linear(duration: 0.3)) {
                animatedProgress = newValue
            }
        }
    }
}

// MARK: - Small Progress Ring (for cards/lists)

struct MiniProgressRing: View {
    let progress: Double
    let color: Color
    let size: CGFloat = 24

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))

            if progress >= 1.0 {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(color)
            }
        }
        .frame(width: size, height: size)
    }
}
