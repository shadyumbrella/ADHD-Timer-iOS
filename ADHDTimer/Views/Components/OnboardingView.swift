import SwiftUI

struct OnboardingView: View {
    @Binding var isComplete: Bool
    @State private var currentPage = 0

    private let pages: [(icon: String, title: String, subtitle: String, colors: [Color])] = [
        (
            "brain.head.profile",
            "Built for Your Brain",
            "ADHD Timer is designed specifically for minds that work differently. No guilt, no pressure — just helpful structure.",
            [Color(red: 0.2, green: 0.5, blue: 1.0), Color(red: 0.4, green: 0.7, blue: 1.0)]
        ),
        (
            "timer",
            "Flexible Focus Sessions",
            "Choose from preset timers or create your own. Short sprints for tough days, deep focus for flow states.",
            [Color(red: 1.0, green: 0.45, blue: 0.35), Color(red: 1.0, green: 0.7, blue: 0.3)]
        ),
        (
            "list.bullet.below.rectangle",
            "Break It Down",
            "Big tasks feel overwhelming. Break them into tiny steps and check them off one by one. Small wins add up.",
            [Color(red: 0.3, green: 0.8, blue: 0.5), Color(red: 0.5, green: 1.0, blue: 0.3)]
        ),
        (
            "trophy.fill",
            "Celebrate Progress",
            "Earn achievements, track streaks, and see your focus grow over time. You're doing better than you think.",
            [Color(red: 0.6, green: 0.4, blue: 1.0), Color(red: 0.9, green: 0.5, blue: 1.0)]
        ),
    ]

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.07, blue: 0.15)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Pages
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        onboardingPage(pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Indicators and button
                VStack(spacing: 24) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(pages.indices, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? pages[currentPage].colors[0] : Color.white.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(index == currentPage ? 1.3 : 1.0)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }

                    // Button
                    Button {
                        if currentPage < pages.count - 1 {
                            withAnimation(.spring(response: 0.4)) {
                                currentPage += 1
                            }
                        } else {
                            PersistenceService.shared.onboardingComplete = true
                            withAnimation(.easeInOut(duration: 0.3)) {
                                isComplete = true
                            }
                        }
                    } label: {
                        Text(currentPage < pages.count - 1 ? "Next" : "Let's Go!")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: pages[currentPage].colors,
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                    }
                    .padding(.horizontal, 40)

                    if currentPage < pages.count - 1 {
                        Button("Skip") {
                            PersistenceService.shared.onboardingComplete = true
                            withAnimation {
                                isComplete = true
                            }
                        }
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.5))
                    }
                }
                .padding(.bottom, 50)
            }
        }
    }

    private func onboardingPage(_ page: (icon: String, title: String, subtitle: String, colors: [Color])) -> some View {
        VStack(spacing: 32) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: page.colors.map { $0.opacity(0.15) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 160, height: 160)

                Image(systemName: page.icon)
                    .font(.system(size: 64))
                    .foregroundStyle(
                        LinearGradient(
                            colors: page.colors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 16) {
                Text(page.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(page.subtitle)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }
}
