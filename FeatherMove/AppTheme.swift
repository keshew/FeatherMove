import SwiftUI

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - App Theme
struct AppTheme {
    static let background      = Color(hex: "F7FDF9")
    static let backgroundAlt   = Color(hex: "ECFDF5")
    static let backgroundLight = Color(hex: "F0FDF4")
    static let card            = Color.white
    static let cardAlt         = Color(hex: "F0FDF4")
    static let divider         = Color(hex: "D1FAE5")
    static let dividerStrong   = Color(hex: "A7F3D0")

    static let primary         = Color(hex: "22C55E")
    static let primaryDark     = Color(hex: "16A34A")
    static let primaryLight    = Color(hex: "4ADE80")

    static let technical       = Color(hex: "3B82F6")
    static let technicalSoft   = Color(hex: "60A5FA")
    static let technicalCyan   = Color(hex: "22D3EE")

    static let action          = Color(hex: "F97316")
    static let actionSoft      = Color(hex: "FB923C")
    static let actionLight     = Color(hex: "FDBA74")

    static let statusOk        = Color(hex: "22C55E")
    static let statusRisk      = Color(hex: "FACC15")
    static let statusDanger    = Color(hex: "EF4444")

    static let textPrimary     = Color(hex: "064E3B")
    static let textSecondary   = Color(hex: "065F46")
    static let textInactive    = Color(hex: "6B7280")

    static let btnPrimaryBg    = Color(hex: "22C55E")
    static let btnPrimaryText  = Color.white
    static let btnSecondaryBg  = Color(hex: "E2E8F0")
    static let btnSecondaryText = Color(hex: "1E293B")

    static let greenGlow       = Color(hex: "22C55E").opacity(0.25)
    static let blueGlow        = Color(hex: "3B82F6").opacity(0.25)
    static let shadow          = Color.black.opacity(0.08)
}

// MARK: - Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.primary)
                    .shadow(color: AppTheme.greenGlow, radius: 8, x: 0, y: 4)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(AppTheme.btnSecondaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.btnSecondaryBg)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct IconButtonStyle: ButtonStyle {
    var color: Color = AppTheme.primary
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Card Modifier
struct CardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.card)
                    .shadow(color: AppTheme.shadow, radius: 8, x: 0, y: 2)
            )
    }
}

extension View {
    func cardStyle(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

// MARK: - Custom Text Field
struct FMTextField: View {
    let title: String
    @Binding var text: String
    var icon: String? = nil
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(AppTheme.primary)
                    .frame(width: 20)
            }
            TextField(title, text: $text)
                .keyboardType(keyboardType)
                .font(.system(size: 15))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppTheme.backgroundLight)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppTheme.divider, lineWidth: 1.5)
                )
        )
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(color.opacity(0.15))
            )
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    var action: (() -> Void)? = nil
    var actionTitle: String = "See All"

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
            if let action = action {
                Button(actionTitle, action: action)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.primary)
            }
        }
    }
}
