import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PanicEntry.timestamp, order: .reverse) private var entries: [PanicEntry]
    @Query private var sessions: [BreathingSession]
    @Query private var settingsResults: [UserSettings]
    
    @State private var showBreathing = false
    @State private var showGrounding = false
    @State private var showColdExposure = false
    @State private var showReassurance = false
    @State private var showBodyScan = false
    @State private var showSituations = false
    @State private var showEducation = false
    @State private var showEmergency = false
    @State private var showJournal = false
    @State private var showSettings = false
    @State private var showCheckIn = false
    @State private var showCBT = false
    @State private var showFearLadder = false
    @State private var showAmbientSounds = false
    @State private var showInsights = false
    @State private var showNervousReset = false
    @State private var showSomatic = false
    @State private var showNocturnal = false
    @State private var showHeartCheck = false
    @State private var showWorryList = false
    @State private var showRecovery = false
    @State private var showPaywall = false
    @State private var entitlement = EntitlementService.shared

    private var settings: UserSettings? { settingsResults.first }
    
    private var daysSinceLastAttack: Int? {
        guard let last = entries.first else { return nil }
        return Calendar.current.dateComponents([.day], from: last.timestamp, to: Date()).day
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                heroSection
                contentSection
            }
        }
        .background {
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [
                        Color(red: 0.04, green: 0.25, blue: 0.30),
                        Color(red: 0.05, green: 0.32, blue: 0.36)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 320)
                AppColors.safetyWhite
            }
            .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $showBreathing) {
            BreathingView(
                initialPattern: settings?.defaultPattern ?? .fourSevenEight,
                sessionDuration: Double(settings?.sessionDurationSec ?? 300),
                hapticEnabled: settings?.hapticEnabled ?? true,
                hapticIntensity: settings?.hapticIntensity ?? .medium
            )
        }
        .fullScreenCover(isPresented: $showGrounding) { GroundingView() }
        .fullScreenCover(isPresented: $showColdExposure) { PremiumGate { ColdExposureView() } }
        .fullScreenCover(isPresented: $showReassurance) { ReassuranceView() }
        .fullScreenCover(isPresented: $showBodyScan) { PremiumGate { BodyScanView() } }
        .fullScreenCover(isPresented: $showSituations) { PremiumGate { SituationGuidesView() } }
        .fullScreenCover(isPresented: $showEducation) { EducationView() }
        .fullScreenCover(isPresented: $showEmergency) { EmergencyView() }
        .fullScreenCover(isPresented: $showCBT) { PremiumGate { ThoughtRecordsListView() } }
        .fullScreenCover(isPresented: $showFearLadder) { PremiumGate { FearLadderView() } }
        .fullScreenCover(isPresented: $showAmbientSounds) { PremiumGate { AmbientSoundsView() } }
        .fullScreenCover(isPresented: $showInsights) { PremiumGate { InsightsView() } }
        .fullScreenCover(isPresented: $showNervousReset) { NervousSystemResetView() }
        .fullScreenCover(isPresented: $showSomatic) { SomaticExercisesView() }
        .fullScreenCover(isPresented: $showNocturnal) { NocturnalPanicView() }
        .fullScreenCover(isPresented: $showHeartCheck) { HeartCheckView() }
        .sheet(isPresented: $showWorryList) { WorryListView() }
        .fullScreenCover(isPresented: $showRecovery) { PostAttackRecoveryView() }
        .sheet(isPresented: $showJournal) { JournalListView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showCheckIn) { DailyCheckInView() }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .onOpenURL { url in
            handleDeepLink(url)
        }
    }

    // MARK: - Hero (dark gradient)

    private var heroSection: some View {
        VStack(spacing: CalmSpace.md) {
            // Top bar (white text)
            HStack {
                Text("CalmNow")
                    .font(CalmType.title)
                    .foregroundStyle(.white)

                Spacer()

                Button { showJournal = true } label: {
                    Image(systemName: "book.closed")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(.white.opacity(0.12))
                        .clipShape(Circle())
                }

                Button { showSettings = true } label: {
                    Image(systemName: "gearshape")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(.white.opacity(0.12))
                        .clipShape(Circle())
                }
            }
            .padding(.top, 4)

            if !entitlement.isPremium {
                PremiumPromoBanner { showPaywall = true }
            }

            if settings?.companionEnabled != false {
                HeroCompanion(message: CompanionMessages.message(
                    daysSinceLastAttack: daysSinceLastAttack,
                    sessionCount: sessions.count
                ))
            }
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.bottom, CalmSpace.xl)
    }

    // MARK: - Content (light)

    private var contentSection: some View {
        VStack(spacing: CalmSpace.lg) {
            // Hero feature tile — Nervous System Reset (the 10X play)
            NervousResetHeroTile { showNervousReset = true }
                .padding(.top, CalmSpace.lg)

            // Main 4 buttons — big touch targets
            LazyVGrid(columns: [GridItem(.flexible(), spacing: CalmSpace.md), GridItem(.flexible(), spacing: CalmSpace.md)], spacing: CalmSpace.md) {
                ToolButton(icon: "lungs.fill", label: "Breathe", color: AppColors.deepTeal) { showBreathing = true }
                ToolButton(icon: "hand.raised.fill", label: "Ground", color: AppColors.deepTeal) { showGrounding = true }
                ToolButton(icon: "snowflake", label: "Cool Down", color: AppColors.deepTeal) { showColdExposure = true }
                ToolButton(icon: "quote.bubble.fill", label: "Reassure", color: AppColors.deepTeal) { showReassurance = true }
            }

            // Secondary tools
            VStack(spacing: CalmSpace.sm) {
                SecondaryToolButton(icon: "figure.mind.and.body", label: "Body Scan", isPremium: !entitlement.isPremium) { showBodyScan = true }
                SecondaryToolButton(icon: "brain.head.profile", label: "Thought Records (CBT)", isPremium: !entitlement.isPremium) { showCBT = true }
                SecondaryToolButton(icon: "stairs", label: "Fear Ladder", isPremium: !entitlement.isPremium) { showFearLadder = true }
                SecondaryToolButton(icon: "waveform", label: "Ambient Sounds", isPremium: !entitlement.isPremium) { showAmbientSounds = true }
                SecondaryToolButton(icon: "chart.line.uptrend.xyaxis", label: "Insights", isPremium: !entitlement.isPremium) { showInsights = true }
                SecondaryToolButton(icon: "figure.flexibility", label: "Somatic Exercises") { showSomatic = true }
                SecondaryToolButton(icon: "moon.stars.fill", label: "Night Mode (3am Panic)") { showNocturnal = true }
                SecondaryToolButton(icon: "heart.text.square.fill", label: "Heart Check — Panic vs Cardiac") { showHeartCheck = true }
                SecondaryToolButton(icon: "list.bullet.clipboard", label: "Worry List") { showWorryList = true }
                SecondaryToolButton(icon: "arrow.up.heart.fill", label: "After the Attack") { showRecovery = true }
                SecondaryToolButton(icon: "book.fill", label: "Situations", isPremium: !entitlement.isPremium) { showSituations = true }
                SecondaryToolButton(icon: "graduationcap.fill", label: "Learn") { showEducation = true }
            }

            // Emergency bar
            HStack(spacing: CalmSpace.md) {
                Button { showEmergency = true } label: {
                    HStack {
                        Image(systemName: "phone.fill")
                        Text("Emergency")
                            .fontWeight(.medium)
                    }
                    .font(.subheadline)
                    .foregroundStyle(AppColors.deepTeal)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppColors.deepTeal.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
                }
                .buttonStyle(CalmPressStyle())

                SOSCallButton(
                    title: EmergencyNumbers.primaryEmergencyLabel,
                    subtitle: "Tap to confirm · hold to call",
                    icon: "exclamationmark.triangle.fill",
                    background: AppColors.warmCoral,
                    number: EmergencyNumbers.primaryEmergencyNumber
                )
            }
            .padding(.bottom, CalmSpace.xl)
        }
        .padding(.horizontal, CalmSpace.xl)
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "calmnow" else { return }
        switch url.host {
        case "sos", "breathe":
            showBreathing = true
        case "checkin":
            showCheckIn = true
        case "ground":
            showGrounding = true
        case "reset":
            showNervousReset = true
        case "heartcheck":
            showHeartCheck = true
        case "worry":
            showWorryList = true
        case "recovery":
            showRecovery = true
        case "night":
            showNocturnal = true
        case "somatic":
            showSomatic = true
        default:
            break
        }
    }
}

private struct NervousResetHeroTile: View {
    let action: () -> Void
    @State private var pulse: CGFloat = 1.0

    var body: some View {
        Button(action: action) {
            HStack(spacing: CalmSpace.md) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 56, height: 56)
                        .scaleEffect(pulse)
                    Image(systemName: "waveform.path.ecg")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("Nervous System Reset")
                            .font(CalmType.headline)
                            .foregroundStyle(.white)
                        Text("NEW")
                            .font(.caption2.bold())
                            .foregroundStyle(Color(red: 0.04, green: 0.25, blue: 0.30))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(.white)
                            .clipShape(Capsule())
                    }
                    Text("60-second vagal protocol — drop heart rate fast")
                        .font(CalmType.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(CalmSpace.lg)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.45, blue: 0.47),
                        Color(red: 0.04, green: 0.25, blue: 0.30)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.xl))
            .shadow(color: AppColors.deepTeal.opacity(0.3), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(CalmPressStyle(scale: 0.98))
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                pulse = 1.08
            }
        }
    }
}

private struct HeroCompanion: View {
    let message: String

    var body: some View {
        HStack(spacing: CalmSpace.md) {
            PalMascot(mood: .greeting, size: 36)
                .frame(width: 56, height: 56)
            Text(message)
                .font(CalmType.subheadline)
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, CalmSpace.md)
        .padding(.vertical, CalmSpace.sm)
        .background(.white.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
    }
}

private struct PremiumPromoBanner: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: CalmSpace.md) {
                Image(systemName: "sparkles")
                    .font(.title3)
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Try Premium — Free for 7 Days")
                        .font(CalmType.headline)
                        .foregroundStyle(.white)
                    Text("CBT, Body Scan, Ambient Sounds & more")
                        .font(CalmType.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            }
            .padding(CalmSpace.lg)
            .background(AppColors.tealGradient)
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        }
        .buttonStyle(CalmPressStyle(scale: 0.98))
    }
}

struct ToolButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: CalmSpace.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 56, height: 56)
                    Image(systemName: icon)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(color)
                }
                Text(label)
                    .font(CalmType.headline)
                    .foregroundStyle(color)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 130)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: CalmRadius.xl)
                    .stroke(.white.opacity(0.6), lineWidth: 1)
                    .blendMode(.overlay)
            )
            .shadow(color: color.opacity(0.10), radius: 14, x: 0, y: 6)
            .shadow(color: .black.opacity(0.04), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(CalmPressStyle())
    }
}

struct SecondaryToolButton: View {
    let icon: String
    let label: String
    var isPremium: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CalmSpace.md) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(AppColors.deepTeal)
                    .frame(width: 30)
                Text(label)
                    .font(CalmType.bodyMedium)
                    .foregroundStyle(.primary)
                if isPremium {
                    PremiumBadge()
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(CalmSpace.lg)
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
            .shadow(color: .black.opacity(0.04), radius: 4)
        }
        .buttonStyle(CalmPressStyle(scale: 0.98))
    }
}
