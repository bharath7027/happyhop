import SwiftUI

/// In-game overlay: coins, score and pause button. Empty areas let taps through to the game.
struct HUDView: View {
    @Environment(GameSession.self) private var session
    var showPause = true

    var body: some View {
        ZStack(alignment: .top) {
            HStack(alignment: .top) {
                StatPill(text: "\(session.coins)") { CoinIcon() }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Coins \(session.coins)")
                Spacer()
                if showPause {
                    Button {
                        session.pause()
                    } label: {
                        Image(systemName: "pause.fill")
                    }
                    .buttonStyle(CircleIconButtonStyle())
                    .accessibilityLabel("Pause")
                } else {
                    Color.clear.frame(width: 46, height: 46)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(session.score)")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                Text("m")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
            .shadow(color: Color(Palette.sky), radius: 0, y: 3)
            .shadow(color: Color(Palette.ink).opacity(0.35), radius: 3, y: 2)
            .allowsHitTesting(false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Score \(session.score) meters")
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
