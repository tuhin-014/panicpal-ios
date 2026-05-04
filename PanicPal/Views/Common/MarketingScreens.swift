import SwiftUI

/// Static snapshot views of CalmNow screens, sized to fit inside an
/// `AppScreenFrame`. They paint a deterministic visual of each feature
/// without depending on real SwiftData state — so they render correctly
/// in paywalls, onboarding sneak previews, and App Store screenshots.
///
/// Why static instead of reusing the real views?
///   - The real views read `@Query` and `@State` and would render empty
///     or fall through PremiumGate when sampled out of context.
///   - Marketing snapshots benefit from a curated "best foot forward"
///     visual that doesn't change per user.
enum MarketingScreens {}

// MARK: - Home preview

extension MarketingScreens {
    struct HomePreview: View {
        var body: some View {
            VStack(spacing: 0) {
                // Dark hero
                VStack(spacing: 10) {
                    HStack {
                        Text("CalmNow")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Circle().fill(.white.opacity(0.18))
                            .frame(width: 26, height: 26)
                            .overlay(Image(systemName: "book.closed")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white))
                        Circle().fill(.white.opacity(0.18))
                            .frame(width: 26, height: 26)
                            .overlay(Image(systemName: "gearshape")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white))
                    }
                    .padding(.horizontal, 16).padding(.top, 12)

                    HStack(spacing: 10) {
                        Circle().fill(.white.opacity(0.18))
                            .frame(width: 38, height: 38)
                            .overlay(Image(systemName: "leaf.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(.white))
                        Text("You've used CalmNow 7 times. You're building a toolkit.")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.92))
                            .lineLimit(2)
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(.white.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                }
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.04, green: 0.25, blue: 0.30),
                            Color(red: 0.05, green: 0.32, blue: 0.36)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                )

                // Light content
                VStack(spacing: 10) {
                    nervousResetTile
                    HStack(spacing: 8) {
                        toolBox(icon: "lungs.fill", label: "Breathe")
                        toolBox(icon: "hand.raised.fill", label: "Ground")
                    }
                    HStack(spacing: 8) {
                        toolBox(icon: "snowflake", label: "Cool Down")
                        toolBox(icon: "quote.bubble.fill", label: "Reassure")
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                Spacer(minLength: 0)
            }
            .background(AppColors.safetyWhite)
        }

        private var nervousResetTile: some View {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(.white.opacity(0.18))
                        .frame(width: 32, height: 32)
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text("Nervous System Reset")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("NEW")
                            .font(.system(size: 7, weight: .bold))
                            .foregroundStyle(AppColors.deepTeal)
                            .padding(.horizontal, 4).padding(.vertical, 1)
                            .background(.white).clipShape(Capsule())
                    }
                    Text("60-second vagal protocol — drop heart rate fast")
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.92))
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(12)
            .background(
                LinearGradient(colors: [
                    Color(red: 0.05, green: 0.45, blue: 0.47),
                    Color(red: 0.04, green: 0.25, blue: 0.30)
                ], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }

        private func toolBox(icon: String, label: String) -> some View {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(AppColors.deepTeal.opacity(0.12))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppColors.deepTeal)
                }
                Text(label)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppColors.deepTeal)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: AppColors.deepTeal.opacity(0.10), radius: 6, y: 3)
        }
    }
}

// MARK: - Breathing preview

extension MarketingScreens {
    struct BreathingPreview: View {
        var body: some View {
            ZStack {
                LinearGradient(colors: [
                    Color(red: 0.04, green: 0.25, blue: 0.30),
                    Color(red: 0.05, green: 0.32, blue: 0.40)
                ], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

                VStack(spacing: 18) {
                    Spacer().frame(height: 6)
                    Text("Breathe in")
                        .font(.system(.title3, design: .rounded, weight: .light))
                        .foregroundStyle(.white)
                    ZStack {
                        Circle().fill(.white.opacity(0.18))
                            .frame(width: 160, height: 160)
                        Circle().stroke(.white.opacity(0.55), lineWidth: 2)
                            .frame(width: 160, height: 160)
                        Text("4")
                            .font(.system(.largeTitle, design: .rounded, weight: .light))
                            .foregroundStyle(.white)
                    }
                    Text("4-7-8 · Cycle 2 of 4")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Nervous reset preview

extension MarketingScreens {
    struct NervousResetPreview: View {
        var body: some View {
            ZStack {
                LinearGradient(colors: [
                    Color(red: 0.05, green: 0.45, blue: 0.47),
                    Color(red: 0.04, green: 0.25, blue: 0.30)
                ], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

                VStack(spacing: 14) {
                    Spacer().frame(height: 8)
                    Text("NERVOUS SYSTEM RESET")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .tracking(2.5)
                        .foregroundStyle(.white.opacity(0.85))
                    ZStack {
                        Circle().fill(.white.opacity(0.10))
                            .frame(width: 170, height: 170)
                        VStack(spacing: 4) {
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 32, weight: .light))
                                .foregroundStyle(.white)
                            Text("00:42")
                                .font(.system(size: 28, weight: .light, design: .rounded))
                                .foregroundStyle(.white)
                                .monospacedDigit()
                        }
                    }
                    Text("Long exhale activates your vagus nerve.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(.horizontal, 20)
                        .multilineTextAlignment(.center)
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach(0..<6) { i in
                            Capsule().fill(i < 3 ? .white : .white.opacity(0.25))
                                .frame(width: i == 2 ? 18 : 6, height: 5)
                        }
                    }
                    .padding(.bottom, 14)
                }
            }
        }
    }
}

// MARK: - Nocturnal preview

extension MarketingScreens {
    struct NocturnalPreview: View {
        var body: some View {
            ZStack {
                LinearGradient(colors: [
                    Color.black,
                    Color(red: 0.02, green: 0.04, blue: 0.10),
                    .black
                ], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

                VStack(spacing: 18) {
                    Spacer().frame(height: 12)
                    Text("NIGHT MODE")
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .tracking(3)
                        .foregroundStyle(.white.opacity(0.4))
                    Spacer()
                    Text("you woke up panicking")
                        .font(.system(.body, design: .rounded, weight: .light))
                        .foregroundStyle(.white.opacity(0.7))
                    Text("you're safe.")
                        .font(.system(.title2, design: .rounded, weight: .medium))
                        .foregroundStyle(.white)
                    ZStack {
                        Circle().fill(.white.opacity(0.06))
                            .frame(width: 140, height: 140)
                        Circle().stroke(.white.opacity(0.25), lineWidth: 1)
                            .frame(width: 140, height: 140)
                        VStack(spacing: 4) {
                            Image(systemName: "moon.stars")
                                .font(.system(size: 22))
                                .foregroundStyle(.white.opacity(0.85))
                            Text("tap when ready")
                                .font(.system(size: 9))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                    }
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Heart Check preview

extension MarketingScreens {
    struct HeartCheckPreview: View {
        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Heart Check")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                    Spacer()
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.gray.opacity(0.4))
                }
                .padding(.horizontal, 14).padding(.top, 12)

                Text("Panic vs cardiac — 7 questions, ~60 seconds.")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)

                VStack(spacing: 8) {
                    questionRow("Pain quality", left: "Pressure / squeezing", right: "Sharp / tingling", side: .right)
                    questionRow("Onset", left: "After exertion", right: "At rest or sudden", side: .right)
                    questionRow("Other symptoms", left: "Cold sweat, jaw pain", right: "Hyperventilating", side: .right)
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)

                Spacer()

                HStack(spacing: 6) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 11, weight: .semibold))
                    Text("If anything feels wrong — call 911")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(AppColors.warmCoral)
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
            .background(Color(red: 0.97, green: 0.98, blue: 0.99))
        }

        enum Side { case left, right }
        private func questionRow(_ title: String, left: String, right: String, side: Side) -> some View {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    pill(left, selected: side == .left)
                    pill(right, selected: side == .right)
                }
            }
        }

        private func pill(_ text: String, selected: Bool) -> some View {
            Text(text)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(selected ? .white : AppColors.deepTeal)
                .padding(.horizontal, 8).padding(.vertical, 5)
                .frame(maxWidth: .infinity)
                .background(selected ? AppColors.deepTeal : AppColors.deepTeal.opacity(0.10))
                .clipShape(Capsule())
        }
    }
}

// MARK: - Insights preview

extension MarketingScreens {
    struct InsightsPreview: View {
        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Insights")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                    Spacer()
                    Text("This week")
                        .font(.system(size: 9, weight: .semibold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(AppColors.deepTeal.opacity(0.12))
                        .foregroundStyle(AppColors.deepTeal)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 14).padding(.top, 12)

                HStack(spacing: 10) {
                    statBox(value: "↓ 38%", label: "Panic frequency", color: AppColors.deepTeal)
                    statBox(value: "12", label: "Tools used", color: Color(red: 0.6, green: 0.4, blue: 0.85))
                }
                .padding(.horizontal, 14)

                VStack(alignment: .leading, spacing: 6) {
                    Text("WEEKLY ATTACKS")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(0..<7) { i in
                            let h: CGFloat = [40, 24, 18, 32, 14, 8, 4][i]
                            VStack(spacing: 4) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(LinearGradient(colors: [
                                        AppColors.deepTeal,
                                        AppColors.deepTeal.opacity(0.5)
                                    ], startPoint: .top, endPoint: .bottom))
                                    .frame(height: h)
                                Text(["M","T","W","T","F","S","S"][i])
                                    .font(.system(size: 8))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .padding(10)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 14)

                Spacer()
            }
            .background(Color(red: 0.97, green: 0.98, blue: 0.99))
        }

        private func statBox(value: String, label: String, color: Color) -> some View {
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(color)
                Text(label)
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
