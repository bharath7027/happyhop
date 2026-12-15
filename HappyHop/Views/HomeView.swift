import SwiftUI

struct HomeView: View {
    @Environment(GameSession.self) private var session

    var body: some View {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-keyart") {
            // Clean marketing art for App Store header images: title only, no controls.
            GeometryReader { geo in
                TitleView(fontSize: geo.size.height * 0.2)
                    .frame(maxWidth: .infinity)
                    .padding(.top, geo.size.height * 0.1)
            }
        } else {
            menu
        }
        #else
        menu
        #endif
    }

    private var menu: some View {
        GeometryReader { geo in
            ZStack(alignment: .topTrailing) {
                VStack(spacing: geo.size.height * 0.03) {
                    TitleView(fontSize: min(geo.size.height * 0.17, 88))

                    Button {
                        session.play()
                    } label: {
                        Label("Play", systemImage: "play.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityLabel("Play")
                    .accessibilityHint("Starts a new game")

                    HStack(spacing: 10) {
                        StatPill(text: "Best \(session.store.highScore)") {
                            Image(systemName: "trophy.fill")
                                .foregroundStyle(Color(Palette.goldDark))
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Best score \(session.store.highScore)")

                        StatPill(text: "\(session.store.totalCoins)") {
                            CoinIcon()
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Total coins \(session.store.totalCoins)")
                    }
                }
                .frame(width: geo.size.width * 0.54)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .padding(.bottom, geo.size.height * 0.1)

                SoundButton()
                    .padding(16)
            }
        }
    }
}

/// The wobbling "Happy Hop" logo. Letters bounce in a gentle wave.
struct TitleView: View {
    var fontSize: CGFloat

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: 0) {
                ForEach(Array("Happy Hop".enumerated()), id: \.offset) { index, letter in
                    Text(String(letter))
                        .offset(y: CGFloat(sin(t * 3.2 + Double(index) * 0.55)) * fontSize * 0.05)
                }
            }
            .font(.system(size: fontSize, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .shadow(color: Color(Palette.sky).opacity(0.9), radius: 0, y: fontSize * 0.06)
            .shadow(color: .black.opacity(0.12), radius: 8, y: 6)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Happy Hop")
        .accessibilityAddTraits(.isHeader)
    }
}

struct SoundButton: View {
    @Environment(GameSession.self) private var session

    var body: some View {
        let on = session.store.soundEnabled
        Button {
            session.toggleSound()
        } label: {
            Image(systemName: on ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(CircleIconButtonStyle())
        .accessibilityLabel("Sound")
        .accessibilityValue(on ? "On" : "Off")
        .accessibilityHint("Double tap to turn sound \(on ? "off" : "on")")
    }
}
