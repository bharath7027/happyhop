import SwiftUI

struct GameOverView: View {
    @Environment(GameSession.self) private var session
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.2)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                header

                HStack(spacing: 12) {
                    StatTile(title: "Score", value: "\(session.score)", highlight: session.isNewBest)
                    StatTile(title: "Best", value: "\(session.store.highScore)")
                    StatTile(title: "Coins", value: "\(session.coins)", icon: AnyView(CoinIcon(size: 20)))
                }

                HStack(spacing: 14) {
                    Button {
                        session.goHome()
                    } label: {
                        Image(systemName: "house.fill")
                    }
                    .buttonStyle(CircleIconButtonStyle())
                    .accessibilityLabel("Home")

                    Button {
                        session.play()
                    } label: {
                        Label("Play Again", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityLabel("Play Again")
                }
            }
            .card()
            .scaleEffect(appeared ? 1 : 0.7)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) { appeared = true }
        }
    }

    @ViewBuilder
    private var header: some View {
        if session.isNewBest {
            HStack(spacing: 10) {
                PulsingStar()
                Text("New Best!")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [Color(Palette.coral), Color(Palette.goldDark)],
                                                    startPoint: .leading, endPoint: .trailing))
                PulsingStar()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("New best score!")
            .accessibilityAddTraits(.isHeader)
        } else {
            Text("Game Over")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(Palette.ink))
                .accessibilityAddTraits(.isHeader)
        }
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    var highlight = false
    var icon: AnyView?

    var body: some View {
        VStack(spacing: 4) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Color(Palette.ink).opacity(0.55))
            HStack(spacing: 6) {
                icon
                Text(value)
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(highlight ? Color(Palette.coralDark) : Color(Palette.ink))
            }
        }
        .frame(minWidth: 88)
        .padding(.vertical, 12)
        .padding(.horizontal, 10)
        .background(Color(UIColor(hex: 0xF3F8FF)), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(value)")
    }
}

private struct PulsingStar: View {
    @State private var big = false

    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: 26))
            .foregroundStyle(Color(Palette.gold))
            .scaleEffect(big ? 1.25 : 0.85)
            .rotationEffect(.degrees(big ? 12 : -12))
            .onAppear {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { big = true }
            }
            .accessibilityHidden(true)
    }
}
