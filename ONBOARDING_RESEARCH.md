# CalmNow Onboarding Redesign -- Competitive Research & Blueprint

## Competitive Onboarding Analysis (Summary)

| App | Screens | Quiz? | Quick Win? | Social Proof? | Paywall Position | Notif Ask |
|-----|---------|-------|------------|---------------|-----------------|-----------|
| Calm | ~8 | Yes (goals, experience) | Yes -- breathe-with-bubble on first screen | App Store rating shown | After goal quiz, before home | Early (after goals) |
| Headspace | 9-10 | Yes (experience, goals, schedule) | No -- but first session bundled w/ download | Minimal | After personalization quiz | After paywall |
| Finch | ~12 | Yes (life context, customizing bird) | Yes -- earn points, name pet during onboarding | Trial timeline visual | Soft paywall after pet creation / investment | After paywall |
| Stoic | ~9 | Yes (mood, goals, habits) | Yes -- first mood check-in during onboarding | "App of the Day" badge, user reviews on paywall | End of quiz, leads with social proof | After paywall |
| Reflectly | ~10 | Yes (nickname, fav color, mood slider) | Yes -- first mood check-in + theme color change | High-priced anchor ($79.99 lifetime) | After first check-in demo | Middle of flow |
| Rootd | ~6 | Minimal | No | Minimal | Moved to START of onboarding (5x revenue) -- dismissible | After paywall |
| Dare | ~7 | Yes (what do you need help with?) | Yes -- SOS audio immediately accessible | 4.9 star rating, 500K downloads | After category selection | After first use |
| Breathwrk | ~7 | Light (goals) | Yes -- first breathing exercise in onboarding | Minimal | After first exercise | Middle |
| How We Feel | ~14 | Yes (emotion vocabulary walkthrough) | Yes -- first emotion check-in | Yale research backing | Free app (no paywall) | After first check-in |
| MindShift CBT | ~5 | Light (anxiety type) | No | Anxiety Canada nonprofit branding | Free app | After setup |

## Key Patterns Distilled

1. VALUE BEFORE PAYWALL: Every high-grossing app (Calm, Finch, Stoic) delivers a "quick win" experience before or alongside the paywall. Users who DO something convert higher than users who READ about features.

2. QUIZ = COMMITMENT DEVICE: Personalization quizzes serve two purposes -- (a) perceived customization and (b) sunk-cost investment. More quiz screens = higher paywall conversion, up to a point. Flo uses 70 screens; wellness apps average 6-8 quiz screens. CalmNow should aim for 4-5 quiz/personalization steps.

3. PAYWALL TIMING: Two winning strategies exist:
   - EARLY SOFT PAYWALL (Rootd model): Show paywall on screen 2-3, fully dismissible. Works when brand is established. Rootd 5x'd revenue this way.
   - POST-QUIZ PAYWALL (Finch/Stoic model): Show paywall after 6-8 screens of investment. Works better for unknown apps. This is the recommended approach for CalmNow.

4. SOCIAL PROOF PLACEMENT: Best on the paywall screen itself (Stoic) or the screen immediately before it. Avoid sprinkling it across every screen -- users feel manipulated.

5. NOTIFICATION PERMISSION: Always AFTER the user has experienced value. Never on screen 1-2. Best practice: after the paywall (whether accepted or dismissed), or during the "set your daily reminder" step.

6. THE BREATHING DEMO: Calm's signature move. Making the user physically breathe during onboarding is the single highest-impact pattern for a panic/anxiety app. It demonstrates the core value proposition in 15 seconds.

## Current CalmNow Onboarding (Gap Analysis)

The existing onboarding has only 3 screens: Welcome -> Disclaimer -> Quick Setup (breathing pattern picker, emergency contact, haptics toggle). Problems:
- No value demonstration -- user never experiences a feature
- No personalization quiz -- no investment or perceived customization
- No paywall in onboarding flow -- relies on in-app paywall triggers
- Disclaimer is a wall of text on screen 2 (high drop-off risk)
- No social proof
- No notification permission request
- No HealthKit permission request

---

## CalmNow Redesigned Onboarding Blueprint (10 Screens)

### Screen 1: "Take a deep breath"
- **Goal**: Instant value delivery + emotional tone-setting (Calm pattern)
- **UI**: Full-screen deep teal gradient. Animated expanding/contracting circle. Text: "Breathe in..." (4s) -> "Hold..." (4s) -> "Breathe out..." (4s). One full cycle auto-plays.
- **Buttons**: "Continue" appears after the cycle completes
- **Rationale**: Opens with the core product experience, not branding. Sets the physiological tone. This is the single most-copied pattern in wellness apps because it works -- Calm proved it.

### Screen 2: "What brings you to CalmNow?"
- **Goal**: Primary goal selection (personalization + segmentation)
- **UI**: Title: "What brings you here?" Subtitle: "Pick your main concern." Large tappable cards (SF Symbol icon + label each): Panic Attacks, General Anxiety, Stress & Overwhelm, Sleep Trouble, Building Calm Habits. Single-select. "Continue" button at bottom.
- **Rationale**: Follows Headspace/Dare pattern. Asking "why are you here" before "who are you" feels more caring than clinical. Answer stored in UserDefaults to personalize home screen card ordering.

### Screen 3: "How often does this affect you?"
- **Goal**: Severity assessment (deepens investment, enables personalized plan copy)
- **UI**: Title: "How often does [selected concern] affect your day?" Options as horizontal pill buttons: Rarely, A few times a week, Daily, Multiple times a day. Subtitle below selection: contextual encouragement (e.g., "Daily? You are not alone -- and these tools can help.").
- **Rationale**: Second quiz screen. Builds the "this app understands me" feeling (Finch/BetterMe pattern). The empathetic response after selection increases trust. Answer stored locally.

### Screen 4: "Have you tried these before?"
- **Goal**: Experience-level gating + continued investment
- **UI**: Title: "Have you tried any of these?" Multi-select toggles: Breathing exercises, Meditation, CBT / Thought journaling, Grounding techniques, None of these. "Continue" button.
- **Rationale**: Third quiz question. Serves two purposes: (a) determines whether to show beginner tips later, (b) each tap is another micro-commitment before paywall (Finch pattern). Stored in UserDefaults.

### Screen 5: "Your plan is ready" (Personalized Summary)
- **Goal**: Transition from quiz to paywall -- show the user their "custom" result
- **UI**: Title: "Your Personalized Calm Plan". Card showing: "[Goal] Relief" with 3-4 recommended features from CalmNow's toolkit, matched to their quiz answers. Example: "For Panic Attacks (Daily): SOS Breathing, CBT Thought Records, Body Scan, Emergency Contacts." Subtle progress bar or checkmark animation. "Unlock Your Plan" button.
- **Rationale**: The "Based on your answers..." summary screen (used by Stoic, Noom, BetterMe). Creates perceived value of the personalization and makes the upcoming paywall feel like unlocking a tailored solution, not a generic gate.

### Screen 6: Paywall
- **Goal**: Convert to trial or paid subscription
- **UI**: Existing PaywallView design (already well-built with benefit rows, product cards, CTA). Add to the top: one line of social proof -- "Loved by thousands for panic & anxiety relief" or App Store rating if available. Keep X-dismiss button. Pre-select annual plan. "Start 7-Day Free Trial" CTA. Restore / Privacy / Terms links at bottom.
- **Rationale**: Paywall at screen 6 of 10 = after 5 screens of investment. This is the Finch/Stoic sweet spot. The quiz answers make the paywall copy feel personal. Dismissible -- users who skip still get value from the remaining screens.

### Screen 7: Quick Breathing Demo (Interactive)
- **Goal**: Second value moment -- deeper engagement for users who dismissed paywall
- **UI**: Title: "Try your first exercise". The 4-7-8 breathing animation (or the pattern from their quiz if they selected breathing experience). Interactive: circle expands/contracts, haptic pulses on transitions. 3 full cycles (~60s). "How do you feel?" prompt after: Better / Same / Not sure. "Continue" button.
- **Rationale**: Users who skipped the paywall need a reason to stay. A 60-second guided breathing exercise is CalmNow's strongest conversion tool. The "How do you feel?" question is a commitment device (Reflectly pattern). Also works as a tutorial for the breathing feature.

### Screen 8: Notification Permission
- **Goal**: Opt-in for daily check-in reminders
- **UI**: Custom pre-permission screen (NOT the raw iOS alert). Title: "Stay on track". Body: "A gentle daily reminder to check in with yourself. Just 2 minutes." Icon: bell with teal accent. "Enable Reminders" button (triggers iOS permission alert). "Not now" skip link below.
- **Rationale**: Permission after value demo = higher opt-in rates. Custom pre-permission screen lets you explain the value before the system alert (which can only be shown once). Headspace and Finch both use this pattern.

### Screen 9: HealthKit + Emergency Contact
- **Goal**: Setup utility features + final personalization
- **UI**: Two sections stacked: (1) HealthKit card -- "Track mindful minutes in Apple Health" with "Connect" button. (2) Emergency Contact card -- "Add someone to call during a panic attack" with name/phone fields (both optional). "Continue" button. "Skip for now" link.
- **Rationale**: Utility setup comes late because it is low-emotion, high-friction. Grouping HealthKit and emergency contact into one screen reduces total screen count. Both are optional. The emergency contact field is a trust signal -- it shows CalmNow takes safety seriously.

### Screen 10: "You are ready" (Completion)
- **Goal**: Transition to main app with confidence
- **UI**: Title: "You are all set." Subtitle: "CalmNow is here whenever you need it -- day or night." Animated checkmark or gentle confetti. Three quick-access cards previewing: "SOS Breathing", "Daily Check-In", "Explore Tools". Large "Get Started" button. Below in small text: medical disclaimer one-liner with link to full disclaimer.
- **Rationale**: Completion screen replaces the old disclaimer-heavy page. The disclaimer is condensed to a single linked line (compliant but not anxiety-inducing). The three preview cards orient the user to the home screen layout, reducing first-session confusion (Headspace checklist pattern).

---

## Screen Type Breakdown

| # | Screen | Type |
|---|--------|------|
| 1 | Breathe with me | VALUE DEMO |
| 2 | What brings you here? | QUIZ |
| 3 | How often? | QUIZ |
| 4 | What have you tried? | QUIZ |
| 5 | Your plan is ready | VALUE PROP (personalized) |
| 6 | Paywall | PAYWALL |
| 7 | Try breathing exercise | VALUE DEMO (interactive) |
| 8 | Enable reminders | PERMISSION |
| 9 | HealthKit + Emergency Contact | PERMISSION + SETUP |
| 10 | You are ready | COMPLETION |

**Ratio**: 2 value demos, 3 quiz screens, 1 value prop, 1 paywall, 2 permission/setup, 1 completion. This matches the pattern seen in Finch (heavy quiz before paywall, value demo after).

## Implementation Notes

- All quiz answers persist via UserDefaults (no backend needed)
- Breathing animation is reusable from existing BreathingExerciseView
- PaywallView already exists and integrates RevenueCat -- embed it as screen 6
- Use SwiftUI TabView with .page style for swipe navigation (already in codebase)
- Disable swipe-back on paywall screen to prevent accidental dismissal
- Track completion rates per screen via lightweight local analytics (optional: PostHog or TelemetryDeck)
- Total estimated implementation: 3-5 days for a solo developer familiar with the codebase

## Sources

- Calm onboarding: theappfuel.com, goodux.appcues.com, screensdesign.com, mobbin.com
- Finch onboarding: retention.blog, screensdesign.com, medium.com/@deepthi.aipm
- Stoic onboarding: screensdesign.com
- Headspace onboarding: tearthemdown.medium.com, mobbin.com
- Rootd paywall: revenuecat.com/blog, apphud.com
- Reflectly onboarding: medium.com/@stephjanecz, screensdesign.com
- How We Feel: screensdesign.com, mobbin.com
- General paywall patterns: dev.to/paywallpro, appagent.com, superwall.com
