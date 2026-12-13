import SwiftUI

struct PauseView: View {
    @Environment(GameSession.self) private var session

    var body: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()

            if let count = session.countdown {
                Text("\(count)")
                    .font(.system(size: 120, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: Color(Palette.sky), radius: 0, y: 6)
                    .id(count)
                    .transition(.scale(scale: 1.6).combined(with: .opacity))
                    .accessibilityLabel("Resuming in \(count)")
            } else {
                VStack(spacing: 18) {
                    Text("Paused")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(Palette.ink))
                        .accessibilityAddTraits(.isHeader)

                    Button {
                        session.resume()
                    } label: {
                        Label("Resume", systemImage: "play.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityLabel("Resume")

                    Button {
                        session.goHome()
                    } label: {
                        Label("Home", systemImage: "house.fill")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityLabel("Home")
                    .accessibilityHint("Quits this run and returns to the home screen")
                }
                .card()
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: session.countdown)
    }
}
