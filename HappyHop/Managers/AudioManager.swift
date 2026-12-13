import AVFoundation

/// Plays synthesized sound effects and looping background music.
@MainActor
final class AudioManager {
    var isEnabled: Bool {
        didSet { applyMusicState() }
    }

    private var pools: [SoundEffect: [AVAudioPlayer]] = [:]
    private var cursors: [SoundEffect: Int] = [:]
    private var music: AVAudioPlayer?
    private var musicActive = false

    init(isEnabled: Bool) {
        self.isEnabled = isEnabled
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        for effect in SoundEffect.allCases {
            let data = SoundSynth.effect(effect)
            let players = (0..<3).compactMap { _ in
                try? AVAudioPlayer(data: data, fileTypeHint: AVFileType.wav.rawValue)
            }
            players.forEach { $0.prepareToPlay() }
            pools[effect] = players
        }
        if let player = try? AVAudioPlayer(data: SoundSynth.music(), fileTypeHint: AVFileType.wav.rawValue) {
            player.numberOfLoops = -1
            player.volume = 0.35
            player.prepareToPlay()
            music = player
        }
    }

    func play(_ effect: SoundEffect) {
        guard isEnabled, let players = pools[effect], !players.isEmpty else { return }
        let index = (cursors[effect] ?? 0) % players.count
        cursors[effect] = index + 1
        let player = players[index]
        player.currentTime = 0
        player.play()
    }

    /// Music plays only while it is both wanted by the game and enabled by the user.
    func setMusicActive(_ active: Bool) {
        musicActive = active
        applyMusicState()
    }

    private func applyMusicState() {
        guard let music else { return }
        if isEnabled && musicActive {
            if !music.isPlaying { music.play() }
        } else if music.isPlaying {
            music.pause()
        }
    }
}
