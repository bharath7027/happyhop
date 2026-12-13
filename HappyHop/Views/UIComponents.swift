import SwiftUI

/// Chunky pastel button used for the main actions (Play, Play Again, Resume).
struct PrimaryButtonStyle: ButtonStyle {
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 20 : 26, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, compact ? 24 : 38)
            .padding(.vertical, compact ? 10 : 14)
            .background(
                LinearGradient(colors: [Color(Palette.coral), Color(Palette.coralDark)],
                               startPoint: .top, endPoint: .bottom),
                in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(0.55), lineWidth: 2))
            .shadow(color: Color(Palette.coralDark).opacity(0.5), radius: 0, y: configuration.isPressed ? 1 : 5)
            .offset(y: configuration.isPressed ? 4 : 0)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Soft white button for secondary actions (Home).
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20, weight: .bold, design: .rounded))
            .foregroundStyle(Color(Palette.ink))
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(.white.opacity(0.9), in: Capsule())
            .shadow(color: .black.opacity(0.12), radius: 0, y: configuration.isPressed ? 1 : 4)
            .offset(y: configuration.isPressed ? 3 : 0)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Small round icon button (sound, pause).
struct CircleIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(Color(Palette.ink))
            .frame(width: 46, height: 46)
            .background(.white.opacity(0.85), in: Circle())
            .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Golden coin drawn with gradients, matching the in-game coin.
struct CoinIcon: View {
    var size: CGFloat = 22

    var body: some View {
        ZStack {
            Circle().fill(Color(Palette.goldDark))
            Circle().fill(Color(Palette.gold)).padding(size * 0.06)
            Circle().strokeBorder(Color(UIColor(hex: 0xF7B92E)), lineWidth: size * 0.08).padding(size * 0.26)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Rounded translucent capsule used for HUD stats.
struct StatPill<Icon: View>: View {
    let text: String
    @ViewBuilder var icon: Icon

    var body: some View {
        HStack(spacing: 8) {
            icon
            Text(text)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color(Palette.ink))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.white.opacity(0.85), in: Capsule())
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }
}

/// Card background used by the pause and game over panels.
struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(24)
            .background(.white.opacity(0.94), in: RoundedRectangle(cornerRadius: 32, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 20, y: 10)
    }
}

extension View {
    func card() -> some View { modifier(CardBackground()) }
}
