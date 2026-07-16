import SwiftUI

// MARK: - Launch / Splash Screen
struct LaunchView: View {
    @Binding var isActive: Bool
    @State private var isVisible = true

    // Phase 1 — background
    @State private var bgOpacity: Double = 0
    @State private var gradientShift: Bool = false

    // Phase 2 — animated feathers / birds
    @State private var feather1Offset: CGSize = CGSize(width: -20, height: 80)
    @State private var feather2Offset: CGSize = CGSize(width: 20, height: -60)
    @State private var feather3Offset: CGSize = CGSize(width: -40, height: -40)
    @State private var feathersVisible: Bool = false

    // Route line
    @State private var routeProgress: CGFloat = 0

    // Floating birds
    @State private var bird1Y: CGFloat = 0
    @State private var bird2Y: CGFloat = 0

    // Phase 3 — logo
    @State private var logoScale: CGFloat = 0.3
    @State private var logoOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30

    // Phase 4 — exit
    @State private var exitScale: CGFloat = 1.0
    @State private var exitOpacity: Double = 1.0

    var body: some View {
        ZStack {
            // MARK: Background gradient
            LinearGradient(
                colors: gradientShift
                    ? [Color(hex: "064E3B"), Color(hex: "16A34A"), Color(hex: "4ADE80")]
                    : [Color(hex: "0F3D2E"), Color(hex: "22C55E"), Color(hex: "86EFAC")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .opacity(bgOpacity)
            .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: gradientShift)

            // MARK: Particle feathers (midground)
            if feathersVisible {
                ForEach(0..<12, id: \.self) { i in
                    FeatherParticle(index: i, isVisible: $isVisible)
                }
            }

            // MARK: Route line (midground)
            RouteLine(progress: routeProgress)
                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                .frame(width: 260, height: 120)
                .offset(y: 60)

            // MARK: Floating bird icons
            Image(systemName: "bird.fill")
                .font(.system(size: 22))
                .foregroundColor(.white.opacity(0.35))
                .offset(x: -80, y: bird1Y)

            Image(systemName: "bird.fill")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.25))
                .offset(x: 90, y: bird2Y)

            // MARK: Logo + title (foreground)
            VStack(spacing: 20) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 110, height: 110)
                    Circle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 130, height: 130)

                    VStack(spacing: 4) {
                        Image(systemName: "truck.box.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                        Image(systemName: "bird.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "4ADE80"))
                    }
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 8) {
                    Text("FeatherMove")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .offset(y: titleOffset)
                        .opacity(logoOpacity)

                    Text("Care for your birds smarter")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .offset(y: titleOffset)
                        .opacity(logoOpacity)
                }

                Spacer()
                Spacer()
            }
        }
        .scaleEffect(exitScale)
        .opacity(exitOpacity)
        .onAppear { startAnimation() }
        .onDisappear { stopAnimations() }
    }

    private func startAnimation() {
        // Phase 1 — background builds in (0–0.6s)
        withAnimation(.easeIn(duration: 0.6)) {
            bgOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true).delay(0.3)) {
            gradientShift = true
        }

        // Phase 2 — feathers + route (0.6–1.4s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            guard isVisible else { return }
            withAnimation(.easeOut(duration: 0.5)) { feathersVisible = true }
            withAnimation(.linear(duration: 1.5).delay(0.2)) { routeProgress = 1.0 }

            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                bird1Y = -25
            }
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true).delay(0.4)) {
                bird2Y = 20
            }
        }

        // Phase 3 — logo + title (1.4–2.2s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.65)) {
                logoScale = 1.0
                logoOpacity = 1.0
                titleOffset = 0
            }
        }

        // Phase 4 — exit (2.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.7) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                exitScale = 1.15
            }
            withAnimation(.easeIn(duration: 0.35).delay(0.1)) {
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isActive = false
            }
        }
    }

    private func stopAnimations() {
        isVisible = false
        bgOpacity = 0
        feathersVisible = false
        routeProgress = 0
        logoScale = 0.3
        logoOpacity = 0
        exitScale = 1.0
        exitOpacity = 1.0
    }
}

// MARK: - Feather Particle
struct FeatherParticle: View {
    let index: Int
    @Binding var isVisible: Bool
    @State private var offset: CGSize = .zero
    @State private var rotation: Double = 0
    @State private var opacity: Double = 0

    var body: some View {
        Image(systemName: index % 3 == 0 ? "leaf.fill" : index % 3 == 1 ? "bird" : "feather")
            .font(.system(size: CGFloat(10 + (index % 4) * 4)))
            .foregroundColor(.white.opacity(0.6))
            .rotationEffect(.degrees(rotation))
            .offset(offset)
            .opacity(opacity)
            .onAppear { animate() }
    }

    private func animate() {
        let xRange: ClosedRange<CGFloat> = -160...160
        let yRange: ClosedRange<CGFloat> = -320...320
        let startX = CGFloat.random(in: xRange)
        let startY = CGFloat.random(in: yRange)
        offset = CGSize(width: startX, height: startY)
        opacity = Double.random(in: 0.3...0.7)

        let dur = Double.random(in: 3.0...6.0)
        let delay = Double(index) * 0.12

        withAnimation(
            Animation.easeInOut(duration: dur)
                .repeatForever(autoreverses: true)
                .delay(delay)
        ) {
            offset = CGSize(
                width: startX + CGFloat.random(in: -40...40),
                height: startY + CGFloat.random(in: -60...60)
            )
            rotation = Double.random(in: -60...60)
            opacity = Double.random(in: 0.1...0.5)
        }
    }
}

// MARK: - Route Line Shape
struct RouteLine: Shape {
    var progress: CGFloat
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let points: [CGPoint] = [
            CGPoint(x: rect.minX, y: rect.maxY),
            CGPoint(x: rect.width * 0.25, y: rect.midY),
            CGPoint(x: rect.width * 0.5, y: rect.minY + 20),
            CGPoint(x: rect.width * 0.75, y: rect.midY),
            CGPoint(x: rect.maxX, y: rect.maxY * 0.3),
        ]
        guard !points.isEmpty else { return path }
        path.move(to: points[0])
        for i in 1..<points.count {
            let prev = points[i - 1]
            let curr = points[i]
            let ctrl = CGPoint(x: (prev.x + curr.x) / 2, y: (prev.y + curr.y) / 2)
            path.addQuadCurve(to: curr, control: ctrl)
        }
        return path.trimmedPath(from: 0, to: progress)
    }
}
