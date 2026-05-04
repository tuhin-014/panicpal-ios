import SwiftUI
import SwiftData

@main
struct PanicPalApp: App {
    init() {
        EntitlementService.shared.configure(apiKey: AppSecrets.revenueCatAPIKey)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            PanicEntry.self,
            EmergencyContact.self,
            FavoriteReassurance.self,
            BreathingSession.self,
            DailyCheckIn.self,
            UserSettings.self,
            LessonProgress.self,
            ThoughtRecord.self,
            FearLadderItem.self,
            FavoriteAmbientSound.self,
            WorryEntry.self
        ])
    }
}

enum AppSecrets {
    /// RevenueCat public iOS API key. Replace before shipping.
    /// Found at https://app.revenuecat.com → Project Settings → API Keys → Public app-specific iOS key.
    static let revenueCatAPIKey = "appl_REPLACE_WITH_REAL_KEY"
}

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settingsResults: [UserSettings]
    @State private var onboardingCompleted = false
    @State private var showSOSBreathing = false
    @State private var showDisclaimer = false
    
    private var settings: UserSettings? { settingsResults.first }
    
    var body: some View {
        Group {
            if showDisclaimer {
                calmNowDisclaimerView
            } else if !onboardingCompleted && settings?.onboardingCompleted != true {
                OnboardingView(isCompleted: $onboardingCompleted)
            } else {
                ShakeDetectingView {
                    if settings?.shakeSOSEnabled != false {
                        showSOSBreathing = true
                        HapticService.shared.playDoubleTap()
                    }
                } content: {
                    HomeView()
                        .fullScreenCover(isPresented: $showSOSBreathing) {
                            BreathingView(
                                initialPattern: settings?.defaultPattern ?? .fourSevenEight,
                                sessionDuration: Double(settings?.sessionDurationSec ?? 300),
                                hapticEnabled: settings?.hapticEnabled ?? true,
                                hapticIntensity: settings?.hapticIntensity ?? .medium
                            )
                        }
                }
            }
        }
        .onAppear {
            if settings?.onboardingCompleted == true {
                onboardingCompleted = true
            }
            let accepted = UserDefaults.standard.bool(forKey: "acceptedCalmNowDisclaimer")
            showDisclaimer = !accepted
            ensureSettings()
        }
        .preferredColorScheme(colorScheme)
    }
    
    // MARK: - Disclaimer View
    private var calmNowDisclaimerView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(spacing: 12) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    Text("Important Health Notice")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 30)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("⚠️ NOT A SUBSTITUTE FOR PROFESSIONAL CARE")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text("CalmNow is a GENERAL WELLNESS APP for relaxation. It is NOT:")
                        .font(.body)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("✗ A substitute for mental health treatment")
                        Text("✗ A diagnostic tool")
                        Text("✗ Emergency medical care")
                    }
                    .font(.body)
                    .padding(.leading, 8)
                    
                    Divider()
                    
                    Text("🆘 Emergency Contacts")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("• For medical emergencies: Call 911")
                        Text("• For mental health crisis: Call or text 988")
                    }
                    .font(.body)
                    
                    Divider()
                    
                    Text("📜 By using this app, you acknowledge:")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("• This is NOT professional medical advice")
                        Text("• For mental health conditions, consult a professional")
                        Text("• If in crisis, contact 988 or 911 immediately")
                    }
                    .font(.caption)
                }
                .padding()
                
                Button(action: {
                    showDisclaimer = false
                    UserDefaults.standard.set(true, forKey: "acceptedCalmNowDisclaimer")
                }) {
                    Text("I Understand — Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                Link("View Privacy Policy", destination: URL(string: "https://tuhin-014.github.io/app-policies/panicpal/privacy-policy.html")!)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.bottom, 30)
            }
        }
        .background(Color(.systemBackground))
    }
    
    private var colorScheme: ColorScheme? {
        switch settings?.theme ?? .system {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
    
    private func ensureSettings() {
        if settingsResults.isEmpty {
            let s = UserSettings()
            modelContext.insert(s)
            try? modelContext.save()
        }
    }
}

// MARK: - Shake Detection via UIKit bridge
struct ShakeDetectingView<Content: View>: UIViewControllerRepresentable {
    let onShake: () -> Void
    @ViewBuilder let content: () -> Content
    
    func makeUIViewController(context: Context) -> ShakeHostingController<Content> {
        let controller = ShakeHostingController(rootView: content(), onShake: onShake)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: ShakeHostingController<Content>, context: Context) {
        uiViewController.rootView = content()
    }
}

class ShakeHostingController<Content: View>: UIHostingController<Content> {
    let onShake: () -> Void
    
    init(rootView: Content, onShake: @escaping () -> Void) {
        self.onShake = onShake
        super.init(rootView: rootView)
    }
    
    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            onShake()
        }
        super.motionEnded(motion, with: event)
    }
    
    override var canBecomeFirstResponder: Bool { true }
}
