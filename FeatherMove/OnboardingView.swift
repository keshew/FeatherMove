import SwiftUI

// MARK: - Onboarding Container
struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompleted: Bool = false
    @State private var currentPage: Int = 0

    var body: some View {
        ZStack {
            TabView(selection: $currentPage) {
                OnboardingPage1(currentPage: $currentPage).tag(0)
                OnboardingPage2(currentPage: $currentPage).tag(1)
                OnboardingPage3(currentPage: $currentPage, onFinish: { hasCompleted = true }).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // Page indicators + skip
            VStack {
                HStack {
                    Spacer()
                    if currentPage < 2 {
                        Button("Skip") { hasCompleted = true }
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(AppTheme.textInactive)
                            .padding(.top, 60)
                            .padding(.trailing, 24)
                    }
                }
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPage ? AppTheme.primary : AppTheme.dividerStrong)
                            .frame(width: i == currentPage ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                    }
                }
                .padding(.bottom, 100)
            }
        }
    }
}

// MARK: - Page 1: Manage bird groups + tap-to-burst
struct OnboardingPage1: View {
    @Binding var currentPage: Int
    @State private var isBurstActive: Bool = false
    @State private var particles: [ParticleDot] = []
    @State private var iconScale: CGFloat = 1.0
    @State private var ringScale: CGFloat = 0.6
    @State private var ringOpacity: Double = 0
    @State private var isVisible = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "064E3B"), Color(hex: "16A34A")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Interactive illustration
                ZStack {
                    // Burst ring
                    Circle()
                        .stroke(Color.white.opacity(0.4), lineWidth: 2)
                        .frame(width: 160, height: 160)
                        .scaleEffect(ringScale)
                        .opacity(ringOpacity)

                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 3)
                        .frame(width: 200, height: 200)
                        .scaleEffect(ringScale * 0.8)
                        .opacity(ringOpacity * 0.7)

                    // Particle burst
                    ForEach(particles) { p in
                        Circle()
                            .fill(p.color)
                            .frame(width: p.size, height: p.size)
                            .offset(p.offset)
                            .opacity(p.opacity)
                    }

                    // Main icon
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 110, height: 110)
                        VStack(spacing: 6) {
                            Image(systemName: "bird.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.white)
                            HStack(spacing: 4) {
                                ForEach(0..<3, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(Color(hex: "4ADE80"))
                                        .frame(width: 18, height: 6)
                                }
                            }
                        }
                    }
                    .scaleEffect(iconScale)
                    .onTapGesture { triggerBurst() }
                }
                .frame(height: 240)

                Text("Tap to explore")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.top, 8)

                Spacer().frame(height: 48)

                VStack(spacing: 12) {
                    Text("Manage bird groups")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Keep every group organized.\nTrack type, count, age and location.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 60)

                Button("Next") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        currentPage = 1
                    }
                }
                .buttonStyle(OnboardingNextButton())
                .padding(.horizontal, 40)
                .padding(.bottom, 160)
            }
        }
        .onDisappear { isVisible = false; resetState() }
    }

    private func triggerBurst() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            iconScale = 1.3
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6).delay(0.1)) {
            iconScale = 1.0
        }

        withAnimation(.easeOut(duration: 0.6)) {
            ringScale = 1.8
            ringOpacity = 0.8
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
            ringOpacity = 0
        }

        particles = (0..<12).map { i in
            let angle = Double(i) / 12.0 * 2 * .pi
            let radius = CGFloat.random(in: 50...110)
            let colors: [Color] = [Color(hex: "4ADE80"), Color(hex: "22C55E"), .white, Color(hex: "86EFAC")]
            return ParticleDot(
                id: UUID(),
                offset: CGSize(width: CGFloat(cos(angle)) * radius, height: CGFloat(sin(angle)) * radius),
                color: colors.randomElement()!,
                size: CGFloat.random(in: 5...12),
                opacity: 0.9
            )
        }
        withAnimation(.easeOut(duration: 0.8)) {
            for i in particles.indices {
                particles[i].opacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            particles = []
        }
    }

    private func resetState() {
        particles = []
        iconScale = 1.0
        ringScale = 0.6
        ringOpacity = 0
    }
}

struct ParticleDot: Identifiable {
    let id: UUID
    var offset: CGSize
    var color: Color
    var size: CGFloat
    var opacity: Double
}

// MARK: - Page 2: Track daily care + drag gesture
struct OnboardingPage2: View {
    @Binding var currentPage: Int
    @State private var dragOffset: CGSize = .zero
    @State private var thermometerLevel: CGFloat = 0.5
    @State private var isVisible = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "1E3A5F"), Color(hex: "3B82F6"), Color(hex: "22D3EE")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Interactive illustration — draggable thermometer
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 220, height: 220)

                    VStack(spacing: 16) {
                        Text("Drag to adjust")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))

                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 28, height: 120)

                            RoundedRectangle(cornerRadius: 8)
                                .fill(temperatureGradient)
                                .frame(width: 28, height: 120 * thermometerLevel)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: thermometerLevel)
                        }
                        .gesture(DragGesture()
                            .onChanged { value in
                                let delta = -value.translation.height / 120
                                thermometerLevel = max(0.05, min(1.0, thermometerLevel + delta / 8))
                            }
                        )

                        HStack(spacing: 8) {
                            ForEach(["🌡️", "💧", "🌾"], id: \.self) { icon in
                                Text(icon)
                                    .font(.system(size: 28))
                                    .offset(x: icon == "🌡️" ? dragOffset.width * 0.2 : 0,
                                           y: icon == "🌡️" ? dragOffset.height * 0.15 : 0)
                            }
                        }
                    }
                }

                Spacer().frame(height: 40)

                VStack(spacing: 12) {
                    Text("Track daily care")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Monitor temperature, water, and feeding.\nGet alerts when conditions aren't right.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 60)

                Button("Next") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        currentPage = 2
                    }
                }
                .buttonStyle(OnboardingNextButton())
                .padding(.horizontal, 40)
                .padding(.bottom, 160)
            }
        }
        .onDisappear { isVisible = false }
    }

    private var temperatureGradient: LinearGradient {
        let level = thermometerLevel
        let colors: [Color] = level > 0.75
            ? [Color(hex: "EF4444"), Color(hex: "F97316")]
            : level > 0.45
            ? [Color(hex: "22C55E"), Color(hex: "22D3EE")]
            : [Color(hex: "3B82F6"), Color(hex: "60A5FA")]
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }
}

// MARK: - Page 3: See insights + scroll parallax
struct OnboardingPage3: View {
    @Binding var currentPage: Int
    let onFinish: () -> Void
    @State private var scrollOffset: CGFloat = 0
    @State private var barHeights: [CGFloat] = [0.4, 0.7, 0.55, 0.9, 0.65, 0.8, 0.5]
    @State private var barsAnimated = false
    @State private var isVisible = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "2D1B69"), Color(hex: "4F46E5"), Color(hex: "7C3AED")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Mini chart illustration
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 260, height: 180)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Weekly Overview")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.9))
                            Spacer()
                            Image(systemName: "chart.bar.fill")
                                .foregroundColor(Color(hex: "4ADE80"))
                                .font(.system(size: 12))
                        }
                        .padding(.horizontal, 16)

                        HStack(alignment: .bottom, spacing: 8) {
                            ForEach(0..<7, id: \.self) { i in
                                let colors: [Color] = [
                                    Color(hex: "22C55E"),
                                    Color(hex: "3B82F6"),
                                    Color(hex: "F97316"),
                                    Color(hex: "22C55E"),
                                    Color(hex: "FACC15"),
                                    Color(hex: "22C55E"),
                                    Color(hex: "3B82F6"),
                                ]
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(colors[i])
                                    .frame(
                                        width: 24,
                                        height: barsAnimated ? barHeights[i] * 90 : 4
                                    )
                                    .animation(
                                        .spring(response: 0.5, dampingFraction: 0.7)
                                        .delay(Double(i) * 0.08),
                                        value: barsAnimated
                                    )
                            }
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 95, alignment: .bottom)
                    }
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        barsAnimated = true
                    }
                }

                Spacer().frame(height: 40)

                VStack(spacing: 12) {
                    Text("See useful insights")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Make better decisions every day.\nAnalyze trends, spot risks, export reports.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 60)

                Button("Get Started") { onFinish() }
                    .buttonStyle(OnboardingNextButton(isLast: true))
                    .padding(.horizontal, 40)
                    .padding(.bottom, 160)
            }
        }
        .onDisappear { isVisible = false }
    }
}

// MARK: - Onboarding Next Button Style
struct OnboardingNextButton: ButtonStyle {
    var isLast: Bool = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundColor(isLast ? Color(hex: "064E3B") : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isLast ? Color.white : Color.white.opacity(0.2))
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
