import Foundation

enum SoundEffect: CaseIterable {
    case jump, coin, hit, tap, fanfare
}

/// Generates all audio in code as 16-bit mono WAV data. No audio files are needed.
enum SoundSynth {
    static let rate: Double = 22050

    private struct Buffer {
        var samples: [Float]
        let wraps: Bool

        init(seconds: Double, wraps: Bool = false) {
            samples = [Float](repeating: 0, count: Int(seconds * SoundSynth.rate))
            self.wraps = wraps
        }

        /// Adds one decaying note. A larger `decay` makes it die away faster.
        mutating func note(start: Double, duration: Double, freq: Double, amp: Float,
                           glideTo: Double? = nil, harmonics: [Float] = [1], decay: Double = 5) {
            let first = Int(start * SoundSynth.rate)
            let count = Int(duration * SoundSynth.rate)
            var phase = 0.0
            for i in 0..<count {
                var index = first + i
                if index >= samples.count {
                    if wraps { index %= samples.count } else { break }
                }
                let t = Double(i) / SoundSynth.rate
                let f = glideTo.map { freq + ($0 - freq) * t / duration } ?? freq
                phase += 2 * .pi * f / SoundSynth.rate
                let attack = min(1, t / 0.006)
                let release = min(1, (duration - t) / 0.02)
                let env = Float(attack * release * exp(-decay * t / duration))
                var v: Float = 0
                for (h, level) in harmonics.enumerated() {
                    v += level * Float(sin(Double(h + 1) * phase))
                }
                samples[index] += v * env * amp
            }
        }

        mutating func noise(start: Double, duration: Double, amp: Float) {
            let first = Int(start * SoundSynth.rate)
            let count = Int(duration * SoundSynth.rate)
            for i in 0..<count where first + i < samples.count {
                let env = Float(exp(-6 * Double(i) / Double(count)))
                samples[first + i] += Float.random(in: -1...1) * env * amp
            }
        }
    }

    static func effect(_ effect: SoundEffect) -> Data {
        switch effect {
        case .jump:
            var b = Buffer(seconds: 0.2)
            b.note(start: 0, duration: 0.16, freq: 420, amp: 0.45, glideTo: 820, harmonics: [1, 0.25], decay: 4)
            return wav(b.samples)
        case .coin:
            var b = Buffer(seconds: 0.4)
            b.note(start: 0, duration: 0.1, freq: 988, amp: 0.38, harmonics: [1, 0.3], decay: 3)
            b.note(start: 0.07, duration: 0.3, freq: 1319, amp: 0.38, harmonics: [1, 0.3], decay: 5)
            return wav(b.samples)
        case .hit:
            var b = Buffer(seconds: 0.45)
            b.note(start: 0, duration: 0.38, freq: 200, amp: 0.6, glideTo: 60, harmonics: [1, 0.5], decay: 5)
            b.noise(start: 0, duration: 0.12, amp: 0.25)
            return wav(b.samples)
        case .tap:
            var b = Buffer(seconds: 0.1)
            b.note(start: 0, duration: 0.07, freq: 660, amp: 0.35, glideTo: 880, decay: 3)
            return wav(b.samples)
        case .fanfare:
            var b = Buffer(seconds: 1.0)
            let notes: [Double] = [523.25, 659.25, 783.99, 1046.5]
            for (i, f) in notes.enumerated() {
                let last = i == notes.count - 1
                b.note(start: Double(i) * 0.11, duration: last ? 0.6 : 0.14, freq: f, amp: 0.3,
                       harmonics: [1, 0.3, 0.1], decay: last ? 4 : 2)
            }
            return wav(b.samples)
        }
    }

    /// A gentle looping music-box arpeggio over C - Am - F - G (about 20 s).
    static func music() -> Data {
        let bpm = 96.0
        let beat = 60 / bpm
        let bars = 8
        var b = Buffer(seconds: Double(bars * 4) * beat, wraps: true)
        let chords: [[Int]] = [[60, 64, 67], [57, 60, 64], [53, 57, 60], [55, 59, 62]]
        let pattern = [0, 1, 2, 3, 2, 1, 2, 1]
        for bar in 0..<bars {
            let chord = chords[(bar / 2) % chords.count]
            let barStart = Double(bar * 4) * beat
            for half in 0..<2 {
                b.note(start: barStart + Double(half * 2) * beat, duration: beat * 1.9,
                       freq: midi(chord[0] - 24), amp: 0.22, harmonics: [1, 0.2], decay: 2.5)
            }
            for (i, p) in pattern.enumerated() {
                let m = chord[p % 3] + 12 + (p == 3 ? 12 : 0)
                b.note(start: barStart + Double(i) * beat / 2, duration: beat * 1.3,
                       freq: midi(m), amp: 0.12, harmonics: [1, 0.15], decay: 4)
            }
        }
        return wav(b.samples)
    }

    private static func midi(_ n: Int) -> Double {
        440 * pow(2, Double(n - 69) / 12)
    }

    private static func wav(_ samples: [Float]) -> Data {
        let byteCount = samples.count * 2
        var data = Data()
        data.reserveCapacity(44 + byteCount)
        func u32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8)); u32(UInt32(36 + byteCount))
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); u32(16); u16(1); u16(1)
        u32(UInt32(rate)); u32(UInt32(rate) * 2); u16(2); u16(16)
        data.append(contentsOf: Array("data".utf8)); u32(UInt32(byteCount))
        for s in samples {
            let clamped = max(-1, min(1, s))
            u16(UInt16(bitPattern: Int16(clamped * 32767)))
        }
        return data
    }
}
