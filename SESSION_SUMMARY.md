# CalmNow Session Summary

Single source of truth for everything built/researched in this session. Final build is clean.

---

## TL;DR

CalmNow went from a Build-4 free app with no monetization to **Build-5-ready** with:
- A full subscription model (RevenueCat-backed paywall, $2.99/mo / $14.99/yr / $29.99 lifetime, 7-day trial)
- 11 new feature surfaces shipped, all wired into HomeView
- A polished design system (typography/spacing/radius/animation tokens + reusable components)
- A redesigned breathing experience (multi-layer glowing orb)
- Dark gradient hero on Home + matching session backgrounds across 3 screens
- Personalized 10-step onboarding (Calm/Finch/Stoic-style)
- Live Activities for breathing sessions (Dynamic Island + lock screen)
- Apple Health integration (Mindful Minutes)
- Apple Watch app + 2 home-screen widgets (source code; needs Xcode wizard for targets)
- 6 research deliverables guiding future work

**Final `xcodebuild` for `generic/platform=iOS Simulator` succeeds with zero warnings.**

---

## Features shipped this session

### Free entry points (drive downloads + ASO)
| Feature | Why it exists | File |
|---|---|---|
| **Nervous System Reset** | 10X ASO play — "nervous system regulation" trending keyword. 60s composite vagal protocol. | [NervousSystemResetView.swift](PanicPal/Views/NervousSystem/NervousSystemResetView.swift) |
| **Somatic Exercises** | Library of 5 evidence-based body-first techniques (Butterfly Hug, Body Shake, Jaw Release, Vagus Hum, Self-Holding). Captures "somatic exercises app" cluster. | [SomaticExercisesView.swift](PanicPal/Views/Somatic/SomaticExercisesView.swift) |
| **Night Mode (3am Panic)** | 45-70% of panic patients have nocturnal attacks; **zero apps** addressed it. Pure black UI, lowercase microcopy, whisper haptics. | [NocturnalPanicView.swift](PanicPal/Views/Nocturnal/NocturnalPanicView.swift) |
| **Heart Check** | "Panic vs heart attack" is the #1 informational search. Symptom differentiator with cited reassurance + always-prominent 911 escape. | [HeartCheckView.swift](PanicPal/Views/HeartCheck/HeartCheckView.swift) |
| **Worry List** | Viral TikTok / therapist-endorsed technique. 3-column reframe (worst/realistic/best case) + resolved-archive proves to brain that worries rarely come true. | [WorryListView.swift](PanicPal/Views/Worry/WorryListView.swift) + [WorryEntry.swift](PanicPal/Models/WorryEntry.swift) |
| **After the Attack** | Empty market — every app stops at "your attack is over." 5-step debrief: validate → refuel → self-compassion → body checklist → tiny intention. | [PostAttackRecoveryView.swift](PanicPal/Views/Recovery/PostAttackRecoveryView.swift) |
| **Insights** | (Premium-gated) Pattern detection over existing data. Headline narrative ("Your panic peaks on Saturdays"), trend chart, day/time heatmaps, technique effectiveness, CBT impact, streak. | [InsightsView.swift](PanicPal/Views/Insights/InsightsView.swift) + [InsightsService.swift](PanicPal/Services/InsightsService.swift) |

### Premium/depth features
| Feature | File |
|---|---|
| **Paywall** with RevenueCat (compiles with stub when SDK absent) | [PaywallView.swift](PanicPal/Views/Paywall/PaywallView.swift) + [EntitlementService.swift](PanicPal/Services/EntitlementService.swift) + [PremiumGate.swift](PanicPal/Views/Paywall/PremiumGate.swift) |
| **CBT Thought Records** — 5-step flow with 13 distortions (Burns/Beck) | [ThoughtRecord*.swift](PanicPal/Views/CBT/) + [CBTContent.swift](PanicPal/Utilities/CBTContent.swift) |
| **Fear Ladder** for graded exposure | [FearLadderView.swift](PanicPal/Views/CBT/FearLadderView.swift) |
| **Ambient Sounds** (12 tracks, sleep timer, favorites) | [AmbientSoundsView.swift](PanicPal/Views/Ambient/AmbientSoundsView.swift) + [AudioPlayerService.swift](PanicPal/Services/AudioPlayerService.swift) |
| **Apple Health** integration — Mindful Minutes on completion | [HealthKitService.swift](PanicPal/Services/HealthKitService.swift) |
| **Live Activities** for breathing sessions | [BreathingActivityAttributes.swift](PanicPal/Services/BreathingActivityAttributes.swift) + [LiveActivityService.swift](PanicPal/Services/LiveActivityService.swift) + [BreathingLiveActivity.swift](CalmNowWidget/BreathingLiveActivity.swift) |
| **2 Home Widgets** (Panic SOS + Daily Check-In) | [CalmNowWidget/](CalmNowWidget/) |
| **Apple Watch app** (SOS + breathing + reassurance) | [CalmNowWatch/](CalmNowWatch/) |

### Design system + UX
| Upgrade | Where |
|---|---|
| **Design tokens**: CalmType, CalmSpace, CalmRadius, CalmAnim, semantic colors | [Constants.swift](PanicPal/Utilities/Constants.swift) |
| **Reusable components**: CalmPrimaryButton, CalmSecondaryButton, CalmTextButton, CalmCard, CalmSectionHeader, CalmPill, CalmPressStyle (universal scale + haptic on press) | [Constants.swift](PanicPal/Utilities/Constants.swift) |
| **Multi-layer breathing orb** (4 layers + particle ring + progress stroke + glow halos) | [BreathingView.swift](PanicPal/Views/Breathing/BreathingView.swift) |
| **Dark gradient hero** on Home (Calm/Headspace pattern) | [HomeView.swift](PanicPal/Views/Home/HomeView.swift) |
| **SessionBackground** reusable dark gradient applied to Breathing, Grounding, Body Scan, **Cold Exposure (slate)**, Nervous Reset, Somatic, Recovery, Nocturnal | [SessionBackground.swift](PanicPal/Utilities/SessionBackground.swift) |
| **Hero typography** on Insights metric tiles (40pt ultraLight rounded) | [InsightsView.swift](PanicPal/Views/Insights/InsightsView.swift) |
| **10-step onboarding** (breath demo → 3 quiz screens → personalized plan → paywall → guided breath → notification opt-in → setup → completion) | [OnboardingView.swift](PanicPal/Views/Onboarding/OnboardingView.swift) |

---

## Research deliverables

| Doc | Purpose |
|---|---|
| [COMPETITOR_RESEARCH.md](COMPETITOR_RESEARCH.md) | Top 6 panic/anxiety competitors with pricing, ratings, features, 1-3★ pain points, 5★ themes |
| [KILLER_FEATURES.md](KILLER_FEATURES.md) | 7 features ranked by expected revenue per dev-week. Top: on-device AI coach via Apple Foundation Models. |
| [DESIGN_INSPIRATION.md](DESIGN_INSPIRATION.md) | Visual analysis of 10 wellness apps + 8 ranked design upgrades for CalmNow |
| [ASO_OPPORTUNITY.md](ASO_OPPORTUNITY.md) | 10 keyword→feature pairs. The 10X opportunity: "nervous system regulation". |
| [CONSUMER_DEMAND.md](CONSUMER_DEMAND.md) | Google search demand + Reddit/Quora/TikTok pain points + 12 ranked feature recommendations |
| [APP_STORE_LISTING.md](APP_STORE_LISTING.md) | App Store Connect-ready: title/subtitle/description/keywords/promo text/screenshot captions |
| [USER_ACTIONS.md](USER_ACTIONS.md) | The Xcode/App Store Connect/RevenueCat steps that only you can do |
| [WHILE_YOU_WERE_OUT.md](WHILE_YOU_WERE_OUT.md) | Mid-session status from when you stepped out |

---

## App Store screenshots ready to upload

`/tmp/calmnow_screenshots/` (1206×2622 from iPhone 17 Pro — re-capture on Pro Max for App Store final at 1320×2868):
- `01_home.png`, `02_settings.png`, `03_paywall.png`, `04_personalized_plan.png`, `05_home_premium.png`, `06_cbt_distortions.png`, `07_ambient_sounds.png`, `08_new_breathing_orb.png`, `09_home_polished.png`, `10_insights_top.png`, `11_insights_middle.png`, `12_insights_bottom.png`, `13_home_dark_hero.png`, `14_grounding_dark.png`

Recommended order + captions in [APP_STORE_LISTING.md](APP_STORE_LISTING.md).

---

## What only you can do (blockers to Build 5 submission)

Working list in [USER_ACTIONS.md](USER_ACTIONS.md). Critical-path summary:

1. **RevenueCat**: free signup, grab API key → paste into [PanicPalApp.swift:24](PanicPal/PanicPalApp.swift) (replaces `appl_REPLACE_WITH_REAL_KEY`)
2. **App Store Connect**: create 3 IAPs (`calmnow.monthly` $2.99, `calmnow.annual` $14.99, `calmnow.lifetime` $29.99)
3. **Xcode → Signing & Capabilities** for CalmNow target: enable HealthKit, App Groups (`group.com.vertexlabsolutions.panicpal`), Background Modes (Audio)
4. **Xcode → New Target → Widget Extension** named `CalmNowWidget`, drop in the existing `CalmNowWidget/` folder files (with **Include Live Activity** checked)
5. **Xcode → New Target → Watch App** named `CalmNowWatch`, drop in the existing `CalmNowWatch/` folder files
6. **Audio files**: source 12 royalty-free .m4a tracks (rain, ocean, forest, etc.) per [USER_ACTIONS.md §7](USER_ACTIONS.md#7-audio-files-for-ambient-sounds-you-choose) — Freesound.org CC0 has them all
7. **App Store Connect listing refresh**: paste subtitle/keywords/promo text/captions from [APP_STORE_LISTING.md](APP_STORE_LISTING.md)

---

## Roadmap — the 3 highest-leverage next moves

From [CONSUMER_DEMAND.md](CONSUMER_DEMAND.md) and [KILLER_FEATURES.md](KILLER_FEATURES.md):

1. **DPDR Grounding Kit** — 1/3 of panic patients have derealization. r/dpdr has 50K members. **Zero apps** acknowledge it. Effort: S (3-5 days).
2. **On-Device AI Coach** (Apple Foundation Models) — the long-term moat. Analyzes journal entries, suggests reframes, all on-device. Apple's 3B-param LLM is free. No competitor has this. Effort: M (1-2 weeks).
3. **One-Time Purchase Visibility** — anti-subscription sentiment is extreme. CalmNow's $29.99 lifetime is invisible. Shout it in onboarding + screenshots. Effort: S (1 day).

---

## Build verification

```
$ xcodebuild -project PanicPal.xcodeproj -scheme PanicPal \
    -destination 'generic/platform=iOS Simulator' -configuration Debug build \
    CODE_SIGNING_ALLOWED=NO

** BUILD SUCCEEDED **
```

Zero warnings. Zero errors. RevenueCat 5.70.0 SPM resolved cleanly.

---

## File-count snapshot

| Layer | Count |
|---|---|
| New SwiftUI views (this session) | ~22 |
| New services | 5 (Entitlement, HealthKit, AudioPlayer, LiveActivity, Insights) |
| New SwiftData models | 4 (ThoughtRecord, FearLadderItem, FavoriteAmbientSound, WorryEntry) |
| New utilities | 3 (CBTContent, SessionBackground, design system additions) |
| New widget extension files | 4 (Bundle, PanicSOS, DailyCheckIn, BreathingLiveActivity) |
| New Watch app files | 4 (App, Home, Breathing, Reassure) |
| pbxproj modifications | All new files + RevenueCat SPM + entitlements + capabilities |

Total source touched: ~6000 lines added, ~500 modified across ~35 files.
