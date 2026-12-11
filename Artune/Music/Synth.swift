import AVFoundation

/// Synthesizer for every instrument, fully procedural.
///
/// The whole melody is rendered ahead of time, off the main thread, and played as
/// a single buffer, so the wand and the sound share one clock.
final class Synth: @unchecked Sendable {   // Used from the main thread; rendering is static and thread-safe.
    static let shared = Synth()
    static let sampleRate: Double = 44_100

    struct RenderedAudio {
        var left: [Float]
        var right: [Float]
    }

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let previewPlayer = AVAudioPlayerNode()
    private let reverb = AVAudioUnitReverb()
    private let format = AVAudioFormat(standardFormatWithSampleRate: Synth.sampleRate, channels: 2)!
    private var isConfigured = false
    private var pausedTime: Double?

    // MARK: - Playback

    func play(_ audio: RenderedAudio) {
        guard startEngine(), let buffer = makeBuffer(audio) else { return }
        player.stop()
        pausedTime = nil
        player.scheduleBuffer(buffer, at: nil, options: [])
        player.play()
    }

    func pause() {
        guard player.isPlaying else { return }
        pausedTime = currentTime
        player.pause()
    }

    func resume() {
        guard pausedTime != nil else { return }
        pausedTime = nil
        player.play()
    }

    func stop() {
        pausedTime = nil
        player.stop()
    }

    /// Seconds since the melody started, from the audio clock.
    var currentTime: Double? {
        if let pausedTime { return pausedTime }
        guard player.isPlaying,
              let nodeTime = player.lastRenderTime,
              let playerTime = player.playerTime(forNodeTime: nodeTime) else { return nil }
        return max(0, Double(playerTime.sampleTime) / playerTime.sampleRate)
    }

    /// Starts the audio engine ahead of the first sound.
    func warmUp() {
        _ = startEngine()
    }

    /// Short preview when an instrument is selected, rendered off the main thread.
    func playPreview(of instrument: Instrument, octaveShift: Int) {
        guard startEngine() else { return }
        let notes = [60, 64, 67].enumerated().map { index, midi in
            MelodyNote(step: index, lengthInSteps: 1, midi: midi + octaveShift,
                       instrument: instrument, velocity: 0.8, point: .zero)
        }
        let melody = Melody(notes: notes, stepCount: 3, stepDuration: 0.14)
        Task.detached(priority: .userInitiated) {
            let audio = Synth.render(melody, tail: 1.0)
            await MainActor.run {
                guard let buffer = self.makeBuffer(audio) else { return }
                self.previewPlayer.stop()
                self.previewPlayer.scheduleBuffer(buffer, at: nil, options: [])
                self.previewPlayer.play()
            }
        }
    }

    private func startEngine() -> Bool {
        configureIfNeeded()
        if !engine.isRunning {
            do { try engine.start() } catch {
                print("Audio engine failed to start: \(error)")
                return false
            }
        }
        return true
    }

    private func makeBuffer(_ audio: RenderedAudio) -> AVAudioPCMBuffer? {
        let frames = AVAudioFrameCount(audio.left.count)
        guard frames > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let channels = buffer.floatChannelData else { return nil }
        buffer.frameLength = frames
        audio.left.withUnsafeBufferPointer { channels[0].update(from: $0.baseAddress!, count: Int(frames)) }
        audio.right.withUnsafeBufferPointer { channels[1].update(from: $0.baseAddress!, count: Int(frames)) }
        return buffer
    }

    private func configureIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)   // plays even when the device is muted
        try? session.setActive(true)

        engine.attach(player)
        engine.attach(previewPlayer)
        engine.attach(reverb)
        reverb.loadFactoryPreset(.mediumRoom)
        reverb.wetDryMix = 22
        let mixer = AVAudioMixerNode()
        engine.attach(mixer)
        engine.connect(player, to: mixer, fromBus: 0, toBus: mixer.nextAvailableInputBus, format: format)
        engine.connect(previewPlayer, to: mixer, fromBus: 0, toBus: mixer.nextAvailableInputBus, format: format)
        engine.connect(mixer, to: reverb, format: format)
        engine.connect(reverb, to: engine.mainMixerNode, format: format)
    }

    // MARK: - Synthesis (runs off the main thread)

    static func render(_ melody: Melody, tail: Double = 2.5) -> RenderedAudio {
        let frameCount = Int((melody.sweepDuration + tail) * sampleRate)
        var left = [Float](repeating: 0, count: frameCount)
        var right = [Float](repeating: 0, count: frameCount)
        let lowest = Float(MusicScale.notes.first!)
        let highest = Float(MusicScale.notes.last! + 24)

        let byStep = Dictionary(grouping: melody.notes, by: \.step)
        for (_, notesInStep) in byStep {
            // Stagger simultaneous notes by 18 ms, low to high, like a strum.
            for (order, note) in notesInStep.sorted(by: { $0.midi < $1.midi }).enumerated() {
                let start = Int((melody.startTime(of: note) + Double(order) * 0.018) * sampleRate)
                let held = Double(note.lengthInSteps) * melody.stepDuration
                // Low notes pan slightly left, high notes slightly right.
                let pan = 0.3 + 0.4 * min(max((Float(note.midi) - lowest) / (highest - lowest), 0), 1)
                let frequency = MusicScale.frequency(ofMidi: note.midi)

                left.withUnsafeMutableBufferPointer { L in
                    right.withUnsafeMutableBufferPointer { R in
                        var out = Output(left: L, right: R, start: start,
                                         leftGain: cos(pan * .pi / 2), rightGain: sin(pan * .pi / 2))
                        switch note.instrument {
                        case .guitar:
                            pluckedString(&out, frequency: frequency, velocity: note.velocity, seconds: held + 0.9)
                        case .bass:
                            // Thicker string: duller attack, longer sustain.
                            pluckedString(&out, frequency: frequency, velocity: note.velocity * 1.2, seconds: held + 1.0,
                                          smoothing: 0.25, decay: 0.9985)
                        case .percussion:
                            drum(&out, midi: note.midi, velocity: note.velocity)
                        case .marimba:
                            additive(&out, frequency: frequency, velocity: note.velocity * 0.9, seconds: 1.6,
                                     partials: [(1, 1.0, 0.55), (3.93, 0.3, 0.12), (9.2, 0.06, 0.04)])
                        case .musicBox:
                            additive(&out, frequency: frequency, velocity: note.velocity * 0.55, seconds: 2.0,
                                     partials: [(1, 1.0, 0.9), (2, 0.2, 0.4), (5.4, 0.12, 0.12)])
                        case .piano:
                            let pitchDecay = pow(261.6 / frequency, 0.3)
                            additive(&out, frequency: frequency, velocity: note.velocity * 0.75,
                                     seconds: min(held + 1.2, 3), release: 0.25,
                                     partials: (1...5).map { n in
                                         let ratio = Double(n) * (1 + 0.0004 * Double(n * n)).squareRoot()
                                         return (ratio, 1 / pow(Double(n), 1.1), 2.0 * pitchDecay / (1 + 0.5 * Double(n - 1)))
                                     })
                        case .trumpet:
                            bowedOrBlown(&out, frequency: frequency, velocity: note.velocity * 0.4, seconds: held + 0.08,
                                         table: trumpetTable, attack: 0.045, release: 0.08, vibratoDepth: 0.003)
                        case .violin:
                            bowedOrBlown(&out, frequency: frequency, velocity: note.velocity * 0.35, seconds: held + 0.15,
                                         table: violinTable, attack: 0.12, release: 0.2, vibratoDepth: 0.005)
                        }
                    }
                }
            }
        }

        // Normalize to avoid clipping when many notes overlap.
        var peak: Float = 0
        for i in 0..<frameCount { peak = max(peak, abs(left[i]), abs(right[i])) }
        if peak > 0 {
            let gain = 0.85 / peak
            for i in 0..<frameCount {
                left[i] *= gain
                right[i] *= gain
            }
        }
        return RenderedAudio(left: left, right: right)
    }

    /// Write target for one note in the stereo buffer.
    private struct Output {
        let left: UnsafeMutableBufferPointer<Float>
        let right: UnsafeMutableBufferPointer<Float>
        let start: Int
        let leftGain: Float
        let rightGain: Float

        func length(for seconds: Double) -> Int {
            max(0, min(left.count - start, Int(seconds * Synth.sampleRate)))
        }

        func add(_ n: Int, _ sample: Float) {
            left[start + n] += sample * leftGain
            right[start + n] += sample * rightGain
        }
    }

    /// Simple envelope: short attack, smooth release.
    private static func edgeEnvelope(_ n: Int, length: Int, attack: Int, release: Int) -> Float {
        var envelope: Float = 1
        if n < attack { envelope = Float(n) / Float(attack) }
        if n > length - release { envelope *= Float(length - n) / Float(release) }
        return envelope
    }

    /// Plucked string: Karplus-Strong.
    private static func pluckedString(_ out: inout Output, frequency: Double, velocity: Float, seconds: Double,
                                      smoothing: Float = 0.5, decay: Float = 0.997) {
        let length = out.length(for: seconds)
        guard length > 0 else { return }
        // The averaging filter adds half a sample of delay, hence the - 0.5.
        let period = max(2, Int((sampleRate / frequency - 0.5).rounded()))
        var string = [Float](repeating: 0, count: period)
        var smooth: Float = 0
        for i in 0..<period {
            smooth += smoothing * (Float.random(in: -1...1) - smooth)   // soft attack, like a finger on a nylon string
            string[i] = smooth * velocity
        }
        let release = min(Int(0.12 * sampleRate), length)
        var index = 0
        for n in 0..<length {
            let next = index + 1 == period ? 0 : index + 1
            let sample = string[index]
            string[index] = 0.5 * (string[index] + string[next]) * decay
            index = next
            out.add(n, sample * edgeEnvelope(n, length: length, attack: 32, release: release))
        }
    }

    /// Marimba, music box and piano: sum of decaying sines.
    /// partials: (frequency ratio, gain, decay time in seconds)
    private static func additive(_ out: inout Output, frequency: Double, velocity: Float, seconds: Double,
                                 release: Double = 0.1, partials: [(Double, Double, Double)]) {
        let length = out.length(for: seconds)
        guard length > 0 else { return }
        let nyquist = sampleRate / 2
        // Each partial is a rotating phasor, so sin() isn't called per sample.
        var re = [Double](), im = [Double](), cosStep = [Double](), sinStep = [Double](), amp = [Double](), decay = [Double]()
        for (ratio, volume, tau) in partials where frequency * ratio < nyquist * 0.9 {
            let w = 2 * Double.pi * frequency * ratio / sampleRate
            re.append(0); im.append(volume)
            cosStep.append(cos(w)); sinStep.append(sin(w))
            amp.append(1); decay.append(exp(-1 / (tau * sampleRate)))
        }
        let releaseSamples = min(Int(release * sampleRate), length)
        for n in 0..<length {
            var sample = 0.0
            for p in 0..<re.count {
                let r = re[p] * cosStep[p] - im[p] * sinStep[p]
                im[p] = re[p] * sinStep[p] + im[p] * cosStep[p]
                re[p] = r
                amp[p] *= decay[p]
                sample += im[p] * amp[p]
            }
            out.add(n, Float(sample) * velocity * edgeEnvelope(n, length: length, attack: 88, release: releaseSamples))
        }
    }

    /// Trumpet and violin: wavetable with vibrato and a brightening attack.
    private static func bowedOrBlown(_ out: inout Output, frequency: Double, velocity: Float, seconds: Double,
                                     table: [Float], attack: Double, release: Double, vibratoDepth: Double) {
        let length = out.length(for: seconds)
        guard length > 0 else { return }
        let size = Double(table.count)
        let attackSamples = max(1, Int(attack * sampleRate))
        let releaseSamples = min(Int(release * sampleRate), length)
        var phase = 0.0
        var filtered: Float = 0
        for n in 0..<length {
            let t = Double(n) / sampleRate
            let vibrato = t > 0.15 ? 1 + vibratoDepth * sin(2 * .pi * 5.5 * t) : 1
            phase += frequency * vibrato * size / sampleRate
            if phase >= size { phase -= size }
            let raw = table[Int(phase)]
            // Low-pass filter that opens during the attack.
            let brightness = Float(0.12 + 0.5 * min(1, Double(n) / Double(attackSamples)))
            filtered += brightness * (raw - filtered)
            out.add(n, filtered * velocity * edgeEnvelope(n, length: length, attack: attackSamples, release: releaseSamples))
        }
    }

    /// Percussion: low notes are kicks, mid notes toms, high notes snares.
    private static func drum(_ out: inout Output, midi: Int, velocity: Float) {
        let length = out.length(for: 0.5)
        guard length > 0 else { return }
        var phase = 0.0
        var previousNoise: Float = 0
        let toneFrequency = MusicScale.frequency(ofMidi: midi) / 2
        for n in 0..<length {
            let t = Double(n) / sampleRate
            var sample: Float
            if midi < 55 {
                // Kick: low sine with a fast pitch drop.
                phase += 2 * .pi * (50 + 90 * exp(-t * 35)) / sampleRate
                sample = Float(sin(phase) * exp(-t * 9))
            } else if midi < 67 {
                // Tom: pitched sine with a little noise on the attack.
                phase += 2 * .pi * toneFrequency * (1 + 0.5 * exp(-t * 30)) / sampleRate
                let noise = Float.random(in: -1...1) * Float(exp(-t * 60)) * 0.3
                sample = Float(sin(phase) * exp(-t * 12)) + noise
            } else {
                // Snare / hi-hat: short bright noise plus a little body.
                let noise = Float.random(in: -1...1)
                let bright = noise - previousNoise
                previousNoise = noise
                phase += 2 * .pi * 190 / sampleRate
                let noiseDecay = midi >= 72 ? 45.0 : 18.0
                sample = bright * 0.5 * Float(exp(-t * noiseDecay)) + Float(sin(phase) * exp(-t * 20)) * 0.4
            }
            out.add(n, sample * velocity * 0.9 * edgeEnvelope(n, length: length, attack: 8, release: 400))
        }
    }

    private static func makeTable(_ harmonics: [Double]) -> [Float] {
        let size = 2048
        var table = [Float](repeating: 0, count: size)
        for (index, amplitude) in harmonics.enumerated() {
            let n = Double(index + 1)
            for i in 0..<size {
                table[i] += Float(amplitude * sin(2 * .pi * n * Double(i) / Double(size)))
            }
        }
        let peak = table.map(abs).max() ?? 1
        return table.map { $0 / peak }
    }

    private static let trumpetTable = makeTable([1, 0.9, 0.75, 0.6, 0.45, 0.32, 0.22, 0.15, 0.1, 0.07])
    private static let violinTable = makeTable((1...14).map { 1 / Double($0) })
}
