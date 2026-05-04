import SwiftUI
import SwiftData

struct AmbientSoundsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var favorites: [FavoriteAmbientSound]
    @State private var player = AudioPlayerService.shared
    @State private var sleepTimerMinutes: Int = 0
    @State private var sleepTimerExpiresAt: Date?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    private let sleepTimerOptions = [0, 5, 15, 30, 60]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let id = player.currentSoundID, let sound = AmbientSoundCatalog.sound(for: id) {
                        nowPlayingCard(sound)
                            .padding(.horizontal)
                    }
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(AmbientSoundCatalog.all) { sound in
                            soundTile(sound)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
                .padding(.top, 8)
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Ambient Sounds")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(sleepTimerOptions, id: \.self) { mins in
                            Button(mins == 0 ? "Off" : "\(mins) minutes") {
                                setSleepTimer(mins)
                            }
                        }
                    } label: {
                        Image(systemName: sleepTimerMinutes > 0 ? "moon.zzz.fill" : "moon.zzz")
                    }
                }
            }
            .onDisappear {
                // Keep playing in background — only stop when user explicitly stops.
            }
        }
    }

    private func nowPlayingCard(_ sound: AmbientSound) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: sound.icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                Text(sound.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    player.togglePlayPause()
                } label: {
                    Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white)
                }
                Button {
                    player.stop()
                } label: {
                    Image(systemName: "stop.circle")
                        .font(.system(size: 32))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            HStack(spacing: 8) {
                Image(systemName: "speaker.fill").foregroundStyle(.white)
                Slider(value: $player.volume, in: 0...1)
                    .tint(.white)
                Image(systemName: "speaker.wave.3.fill").foregroundStyle(.white)
            }
            if let expires = sleepTimerExpiresAt {
                Text("Sleep timer: stops at \(expires.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding()
        .background(AppColors.tealGradient)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func soundTile(_ sound: AmbientSound) -> some View {
        let isFavorite = favorites.contains { $0.soundID == sound.id }
        let isCurrent = player.isCurrent(sound)
        return Button {
            if isCurrent {
                player.togglePlayPause()
            } else {
                player.play(sound: sound)
            }
            HapticService.shared.playTap()
        } label: {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: sound.icon)
                        .font(.system(size: 40))
                        .foregroundStyle(isCurrent ? .white : AppColors.deepTeal)
                        .frame(maxWidth: .infinity, minHeight: 80)
                    Button {
                        toggleFavorite(sound)
                    } label: {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.subheadline)
                            .foregroundStyle(isFavorite ? AppColors.warmCoral : (isCurrent ? .white : .secondary))
                    }
                    .padding(8)
                }
                Text(sound.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(isCurrent ? .white : .primary)
                if !sound.isAvailable {
                    Text("Coming Soon")
                        .font(.caption2)
                        .foregroundStyle(isCurrent ? .white.opacity(0.85) : .secondary)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(isCurrent ? AnyShapeStyle(AppColors.tealGradient) : AnyShapeStyle(Color(.systemBackground)))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.04), radius: 4)
            .opacity(sound.isAvailable ? 1.0 : 0.55)
        }
        .buttonStyle(.plain)
    }

    private func toggleFavorite(_ sound: AmbientSound) {
        if let existing = favorites.first(where: { $0.soundID == sound.id }) {
            modelContext.delete(existing)
        } else {
            modelContext.insert(FavoriteAmbientSound(soundID: sound.id))
        }
        try? modelContext.save()
        HapticService.shared.playTap(intensity: 0.4)
    }

    private func setSleepTimer(_ minutes: Int) {
        sleepTimerMinutes = minutes
        guard minutes > 0 else {
            sleepTimerExpiresAt = nil
            return
        }
        let expires = Date().addingTimeInterval(Double(minutes * 60))
        sleepTimerExpiresAt = expires
        Task {
            try? await Task.sleep(nanoseconds: UInt64(minutes * 60) * 1_000_000_000)
            if let scheduled = sleepTimerExpiresAt, abs(scheduled.timeIntervalSince(expires)) < 1 {
                player.stop()
                sleepTimerMinutes = 0
                sleepTimerExpiresAt = nil
            }
        }
    }
}
