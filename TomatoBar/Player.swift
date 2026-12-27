import AVFoundation
import SwiftUI

class TBPlayer: ObservableObject {
    private var windupSound: AVAudioPlayer
    private var dingSound: AVAudioPlayer
    private var tickingSound: AVAudioPlayer
    private var tickingRequested = false

    @AppStorage("windupVolume") var windupVolume: Double = 1.0 {
        didSet {
            setVolume(windupSound, windupVolume)
        }
    }
    @AppStorage("dingVolume") var dingVolume: Double = 1.0 {
        didSet {
            setVolume(dingSound, dingVolume)
        }
    }
    @AppStorage("tickingVolume") var tickingVolume: Double = 1.0 {
        didSet {
            setVolume(tickingSound, tickingVolume)
            playTickingIfNeeded()
        }
    }

    private func setVolume(_ sound: AVAudioPlayer, _ volume: Double) {
        if volume <= 0, sound.isPlaying {
            sound.stop()
        }
        sound.setVolume(Float(volume), fadeDuration: 0)
    }

    init() {
        let windupSoundAsset = NSDataAsset(name: "windup")
        let dingSoundAsset = NSDataAsset(name: "ding")
        let tickingSoundAsset = NSDataAsset(name: "ticking")

        let wav = AVFileType.wav.rawValue
        do {
            windupSound = try AVAudioPlayer(data: windupSoundAsset!.data, fileTypeHint: wav)
            dingSound = try AVAudioPlayer(data: dingSoundAsset!.data, fileTypeHint: wav)
            tickingSound = try AVAudioPlayer(data: tickingSoundAsset!.data, fileTypeHint: wav)
        } catch {
            fatalError("Error initializing players: \(error)")
        }

        tickingSound.numberOfLoops = -1

        setVolume(windupSound, windupVolume)
        setVolume(dingSound, dingVolume)
        setVolume(tickingSound, tickingVolume)
    }

    func playWindup() {
        guard windupVolume > 0 else { return }
        windupSound.play()
    }

    func playDing() {
        guard dingVolume > 0 else { return }
        dingSound.play()
    }

    func startTicking() {
        tickingRequested = true
        playTickingIfNeeded()
    }

    private func playTickingIfNeeded() {
        if tickingRequested, tickingVolume > 0, !tickingSound.isPlaying {
            tickingSound.play()
        }
    }

    func stopTicking() {
        tickingRequested = false
        tickingSound.stop()
    }
}
