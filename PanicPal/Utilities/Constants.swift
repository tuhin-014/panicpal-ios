import SwiftUI

enum AppColors {
    static let deepTeal = Color(hex: "0D7377")
    static let softLavender = Color(hex: "E8D5F5")
    static let safetyWhite = Color(hex: "FAFAFA")
    static let warmCoral = Color(hex: "FF6B6B")
    static let calmNavy = Color(hex: "1A1A2E")

    // Semantic surfaces
    static let surface = Color(.systemBackground)
    static let surfaceElevated = Color(.secondarySystemBackground)
    static let textSecondary = Color.secondary
    static let divider = Color.gray.opacity(0.15)

    static let tealGradient = LinearGradient(
        colors: [deepTeal, deepTeal.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let lavenderGradient = LinearGradient(
        colors: [softLavender, softLavender.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Design System

enum CalmType {
    static let largeTitle = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let title = Font.system(.title2, design: .rounded, weight: .bold)
    static let titleSmall = Font.system(.title3, design: .rounded, weight: .semibold)
    static let headline = Font.system(.headline, design: .rounded, weight: .semibold)
    static let bodyMedium = Font.system(.body, design: .rounded, weight: .medium)
    static let body = Font.system(.body, design: .rounded, weight: .regular)
    static let subheadline = Font.system(.subheadline, design: .rounded, weight: .regular)
    static let caption = Font.system(.caption, design: .rounded, weight: .regular)
    static let captionBold = Font.system(.caption, design: .rounded, weight: .semibold)
    /// Tracked uppercase used for section eyebrows: "DAY STREAK", "NIGHT MODE", etc.
    static let label = Font.system(.caption2, design: .rounded, weight: .semibold)
    static let monoTimer = Font.system(.title2, design: .rounded, weight: .light).monospacedDigit()
}

enum CalmSpace {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    static let huge: CGFloat = 40
}

enum CalmRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 14
    static let xl: CGFloat = 16
    static let xxl: CGFloat = 20
}

enum CalmAnim {
    static let quick: Animation = .easeOut(duration: 0.18)
    static let standard: Animation = .easeInOut(duration: 0.28)
    static let gentle: Animation = .easeInOut(duration: 0.4)
    static let spring: Animation = .spring(response: 0.45, dampingFraction: 0.78)
    static let pop: Animation = .spring(response: 0.35, dampingFraction: 0.65)
}

// MARK: - Reusable components

/// Tap-press scale + haptic. Use on every interactive element for kinetic feel.
struct CalmPressStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    var hapticIntensity: Float? = 0.4

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(CalmAnim.quick, value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, newValue in
                if newValue, let i = hapticIntensity {
                    HapticService.shared.playTap(intensity: i)
                }
            }
    }
}

/// Primary CTA: filled teal pill, white label.
struct CalmPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var enabled: Bool = true
    var loading: Bool = false
    var fullWidth: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CalmSpace.sm) {
                if loading {
                    ProgressView().tint(.white)
                } else if let icon {
                    Image(systemName: icon).font(.subheadline.weight(.semibold))
                }
                Text(title).font(CalmType.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.horizontal, CalmSpace.xxl)
            .padding(.vertical, CalmSpace.lg)
            .background(enabled ? AppColors.deepTeal : AppColors.deepTeal.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        }
        .disabled(!enabled || loading)
        .buttonStyle(CalmPressStyle())
    }
}

/// Secondary CTA: ghost / tinted background.
struct CalmSecondaryButton: View {
    let title: String
    var icon: String? = nil
    var fullWidth: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CalmSpace.sm) {
                if let icon {
                    Image(systemName: icon).font(.subheadline.weight(.semibold))
                }
                Text(title).font(CalmType.headline)
            }
            .foregroundStyle(AppColors.deepTeal)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.horizontal, CalmSpace.xxl)
            .padding(.vertical, CalmSpace.lg)
            .background(AppColors.deepTeal.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        }
        .buttonStyle(CalmPressStyle())
    }
}

/// Plain text button.
struct CalmTextButton: View {
    let title: String
    var color: Color = AppColors.deepTeal
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(CalmType.subheadline)
                .foregroundStyle(color)
        }
        .buttonStyle(CalmPressStyle(scale: 0.97, hapticIntensity: nil))
    }
}

/// Card surface with consistent radius / shadow / padding.
struct CalmCard<Content: View>: View {
    var padding: CGFloat = CalmSpace.lg
    var background: Color = AppColors.surfaceElevated
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
    }
}

/// Title + subtitle pattern used across screens.
struct CalmSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var alignment: HorizontalAlignment = .leading

    var body: some View {
        VStack(alignment: alignment, spacing: CalmSpace.xs) {
            Text(title)
                .font(CalmType.title)
                .foregroundStyle(AppColors.deepTeal)
            if let subtitle {
                Text(subtitle)
                    .font(CalmType.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
            }
        }
    }
}

/// Pill-shaped capsule for badges / tags.
struct CalmPill: View {
    let text: String
    var color: Color = AppColors.deepTeal
    var background: Color? = nil

    var body: some View {
        Text(text)
            .font(CalmType.captionBold)
            .foregroundStyle(.white)
            .padding(.horizontal, CalmSpace.md)
            .padding(.vertical, CalmSpace.xs)
            .background(background ?? color)
            .clipShape(Capsule())
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

enum ReassuranceMessages {
    static let all: [String] = [
        "This will pass. It always does.",
        "You've survived every panic attack so far — 100% success rate.",
        "Your body is not in danger. This is adrenaline, not a heart attack.",
        "This feeling is temporary. It peaks in 10 minutes, then fades.",
        "You are safe right now, right here.",
        "Thousands of people are feeling this exact thing right now. You're not alone.",
        "Your brain is sending a false alarm. You can override it.",
        "In 10 minutes, this will be a memory.",
        "You are stronger than this moment.",
        "Breathe. You've got this.",
        "Your heart is strong. It's doing its job.",
        "Panic attacks are uncomfortable, never dangerous.",
        "You don't have to fight this. Just let it pass through you.",
        "Your body is trying to protect you. Thank it, then let go.",
        "This is just adrenaline. It has an expiration time.",
        "You've been here before. You know how it ends — you're fine.",
        "Right now, name one thing you're grateful for.",
        "Put your hand on your chest. Feel your heartbeat. You're alive and safe.",
        "This panic attack has a timer. It physically cannot last forever.",
        "You are not going crazy. This is a well-understood biological response.",
        "The worst that can happen is discomfort. You can handle discomfort.",
        "Float through it. Don't fight. Just float.",
        "Your body will calm itself. It's designed to.",
        "Think of the last time this happened. You survived. You'll survive this too.",
        "After this passes, you'll feel relief. That relief is coming."
    ]
}

enum TriggerTags {
    static let all = ["Work", "Social", "Health worry", "Caffeine", "Poor sleep", "Driving", "Public place", "Night/bedtime", "News/media", "Unknown", "Custom"]
}

enum TechniqueOptions {
    static let all = ["Breathing", "Grounding", "Cold exposure", "Reassurance cards", "Body scan", "Calling someone", "Situation guide", "Other"]
}

enum DurationOptions {
    static let minutes = [5, 10, 15, 20, 30, 60]
}

enum SessionDurationOptions {
    static let seconds = [180, 300, 600]
    static func label(for sec: Int) -> String {
        "\(sec / 60) min"
    }
}

enum CompanionMessages {
    static func message(daysSinceLastAttack: Int?, sessionCount: Int) -> String {
        let messages: [String] = {
            var m = [
                "Rough day? I'm right here.",
                "Remember: you've survived 100% of your worst days.",
                "Just checking in. How are you today?",
                "Fun fact: research suggests slow exhales may help activate your vagus nerve. Science is cool.",
                "You're doing great. One breath at a time."
            ]
            if let days = daysSinceLastAttack, days > 0 {
                m.append("Hey, you haven't logged an attack in \(days) day\(days == 1 ? "" : "s"). That's progress.")
            }
            if sessionCount > 0 {
                m.append("You've used CalmNow \(sessionCount) time\(sessionCount == 1 ? "" : "s"). You're building a toolkit.")
            }
            return m
        }()
        return messages.randomElement() ?? "You've got this."
    }
}
