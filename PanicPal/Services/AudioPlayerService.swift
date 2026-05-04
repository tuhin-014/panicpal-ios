import AVFoundation
import SwiftUI

/// Looping background audio player for ambient sounds.
/// Audio files must be added to the app bundle (mp3 or m4a). See AmbientSoundCatalog for expected filenames.
@MainActor
@Observable
final class AudioPlayerService {
    static let shared = AudioPlayerService()

    var currentSoundID: String?
    var isPlaying: Bool = false
    var volume: Float = 0.7 {
        didSet { player?.volume = volume }
    }

    private var player: AVAudioPlayer?

    private init() {}

    func play(sound: AmbientSound) {
        configureSession()
        guard let url = sound.fileURL else {
            currentSoundID = sound.id
            isPlaying = false
            return
        }
        do {
            player?.stop()
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = -1
            p.volume = volume
            p.prepareToPlay()
            p.play()
            player = p
            currentSoundID = sound.id
            isPlaying = true
        } catch {
            isPlaying = false
        }
    }

    func togglePlayPause() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
        currentSoundID = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    func isCurrent(_ sound: AmbientSound) -> Bool {
        currentSoundID == sound.id
    }

    private func configureSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // session config errors are non-fatal here
        }
    }
}

struct AmbientSound: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let filename: String?       // bundle resource (without extension) — nil = "coming soon" placeholder
    let fileExt: String

    var fileURL: URL? {
        guard let filename else { return nil }
        return Bundle.main.url(forResource: filename, withExtension: fileExt)
    }

    var isAvailable: Bool { fileURL != nil }
}

enum AmbientSoundCatalog {
    static let all: [AmbientSound] = [
        AmbientSound(id: "rain", title: "Rain", icon: "cloud.rain", filename: "rain", fileExt: "m4a"),
        AmbientSound(id: "ocean", title: "Ocean Waves", icon: "water.waves", filename: "ocean", fileExt: "m4a"),
        AmbientSound(id: "forest", title: "Forest", icon: "leaf", filename: "forest", fileExt: "m4a"),
        AmbientSound(id: "stream", title: "Stream", icon: "drop", filename: "stream", fileExt: "m4a"),
        AmbientSound(id: "fire", title: "Fireplace", icon: "flame", filename: "fire", fileExt: "m4a"),
        AmbientSound(id: "wind", title: "Wind", icon: "wind", filename: "wind", fileExt: "m4a"),
        AmbientSound(id: "white_noise", title: "White Noise", icon: "waveform", filename: "white_noise", fileExt: "m4a"),
        AmbientSound(id: "pink_noise", title: "Pink Noise", icon: "waveform.path", filename: "pink_noise", fileExt: "m4a"),
        AmbientSound(id: "brown_noise", title: "Brown Noise", icon: "waveform.path.ecg", filename: "brown_noise", fileExt: "m4a"),
        AmbientSound(id: "thunder", title: "Distant Thunder", icon: "cloud.bolt", filename: "thunder", fileExt: "m4a"),
        AmbientSound(id: "night", title: "Night Crickets", icon: "moon.stars", filename: "night", fileExt: "m4a"),
        AmbientSound(id: "cafe", title: "Coffee Shop", icon: "cup.and.saucer", filename: "cafe", fileExt: "m4a")
    ]

    static func sound(for id: String) -> AmbientSound? {
        all.first { $0.id == id }
    }
}
