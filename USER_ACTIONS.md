# CalmNow — Build 5/6/7 setup checklist

Status: **iOS app builds clean** with all paywall, CBT, ambient sounds, and HealthKit code wired in. Verified via `xcodebuild -scheme PanicPal -destination 'generic/platform=iOS Simulator' build` → BUILD SUCCEEDED, zero warnings.

What's already done in `project.pbxproj`:
- ✅ All 12 new Swift files added to the CalmNow target (Services, Utilities, Views/Paywall, Views/CBT, Views/Ambient, Views/Onboarding rewrite)
- ✅ `BreathingActivityAttributes` + `LiveActivityService` for Live Activities
- ✅ `PanicPal/CalmNow.entitlements` linked via `CODE_SIGN_ENTITLEMENTS`
- ✅ RevenueCat 5.x added as Swift Package Manager dependency
- ✅ Build number bumped from 4 to 5
- ✅ Info.plist: HealthKit usage descriptions, Background Audio mode, `calmnow://` URL scheme, `NSSupportsLiveActivities`

What still requires you in Xcode / App Store Connect / RevenueCat:

---

## 1. RevenueCat (10 min)

1. Sign up at https://app.revenuecat.com (free tier covers up to $2.5K/mo).
2. Create a new project named **CalmNow**.
3. **Project Settings → API Keys**: copy the **Public app-specific iOS key** (starts with `appl_…`).
4. Open `PanicPal/PanicPalApp.swift`, replace `appl_REPLACE_WITH_REAL_KEY` with the real key.
5. **Apps**: add iOS app with bundle ID `com.vertexlabsolutions.panicpal`.
6. **Entitlements**: create one called exactly `premium`.
7. **Products**: add three (these IDs must match exactly):
   - `calmnow.monthly` — auto-renewing, $2.99/month, 7-day intro free trial
   - `calmnow.annual`  — auto-renewing, $14.99/year, 7-day intro free trial
   - `calmnow.lifetime` — non-consumable, $29.99
8. Attach all 3 products to the `premium` entitlement.
9. **Offerings**: create the default offering, add all 3 products as packages.

---

## 1b. Family Sharing on Lifetime IAP (1 minute, free)

When you create the `calmnow.lifetime` IAP in App Store Connect, **enable the Family Sharing toggle on it**:

App Store Connect → Apps → CalmNow → In-App Purchases → `calmnow.lifetime` → **Family Sharing** → ON

This lets the lifetime buyer share access with up to 5 family members at no extra cost. The paywall and Settings already advertise this. (Subscriptions can also be Family-Shared but the value prop matters most for the one-shot lifetime tier.)

## 1c. Generate promo / offer codes for marketers, reviewers, friends (5 minutes)

App Store Connect gives you **100 free promo codes per app per quarter**:

1. App Store Connect → Apps → CalmNow → **Pricing and Availability** → **Promo Codes** → request codes for the IAP you want.
2. Or for subscriptions, configure offer codes: App Store Connect → Subscriptions → `calmnow.annual` → **Subscription Pricing** → **Offer Codes** → create a custom code (e.g. `FRIENDS50` for 50% off the first year, or `FREEYEAR` for 1 year free).
3. Share the redemption URL or just the code.

Users redeem in-app via Settings → **Redeem Code or Promo** (already wired) or in the Paywall footer ("Have a code?"). This opens Apple's native sheet — RevenueCat handles the entitlement automatically.

---

## 2. App Store Connect IAPs (15 min)

App Store Connect → My Apps → CalmNow → **Subscriptions** and **In-App Purchases**:

### Subscription Group: "CalmNow Premium"
- `calmnow.monthly` — Auto-Renewable, $2.99/mo, 7-day free trial intro offer
- `calmnow.annual`  — Auto-Renewable, $14.99/yr, 7-day free trial intro offer

### Non-Consumable
- `calmnow.lifetime` — $29.99

For each: add display name, description, screenshot of paywall (you can use the placeholder gradient one for first submit; Apple usually accepts).

Status will be "Ready to Submit" — submit them with your next build.

---

## 3. Xcode — SPM (already done)

✅ RevenueCat is already in the project file. When you open Xcode it'll resolve to 5.70.0 (or newer) automatically. No action needed.

---

## 4. Xcode — capabilities (5 min)

The entitlements **file** (`PanicPal/CalmNow.entitlements`) is already linked, but Apple requires you to confirm capabilities in **Signing & Capabilities** so they get provisioned correctly. Select the **CalmNow** target → **Signing & Capabilities** → **+ Capability**, add:

1. **HealthKit** — no clinical health records needed; just check the box
2. **App Groups** — confirm `group.com.vertexlabsolutions.panicpal` is checked (entitlement file already declares it)
3. **Background Modes** — check **Audio, AirPlay, and Picture in Picture**

If you see "Provisioning profile doesn't include …" errors after, click **Try Again** under Signing — Xcode will regenerate the profile.

---

## 5. Xcode — add Widget extension target (15 min)

1. **File → New → Target… → Widget Extension**.
2. Product Name: `CalmNowWidget`. Uncheck "Include Configuration Intent". Check **"Include Live Activity"**.
3. Replace the auto-generated files in the new target with the ones already on disk under `CalmNowWidget/`:
   - `CalmNowWidgetBundle.swift`
   - `PanicSOSWidget.swift`
   - `DailyCheckInWidget.swift`
   - `BreathingLiveActivity.swift` (Live Activity for ongoing breathing sessions)
   - `Info.plist` (overwrite)
   - `CalmNowWidget.entitlements` (link via Build Settings → Code Signing Entitlements)
4. **Signing & Capabilities** for the widget target → add **App Groups** → check `group.com.vertexlabsolutions.panicpal`.
5. Build & run on device. Long-press home screen → + → search "CalmNow" — both widgets should appear.
6. Start a breathing session in CalmNow → check that a Live Activity appears in the Dynamic Island and lock screen with the current breathing phase ("Inhale"/"Hold"/"Exhale") and total countdown.

---

## 6. Xcode — add Watch app target (20 min)

1. **File → New → Target… → Watch App** (under watchOS).
2. Product Name: `CalmNowWatch`. Bundle ID will auto-suffix to `com.vertexlabsolutions.panicpal.watchkitapp`.
3. Choose "App" lifecycle (SwiftUI).
4. Replace the auto-generated files with the ones already on disk under `CalmNowWatch/`:
   - `CalmNowWatchApp.swift`
   - `WatchHomeView.swift`
   - `WatchBreathingView.swift`
   - `WatchReassureView.swift`
   - `Info.plist` (overwrite)
5. Set deployment target: **watchOS 10.0** minimum.
6. Build for an Apple Watch simulator paired with iPhone simulator — verify the SOS button triggers haptics.

---

## 7. Audio files for ambient sounds (you choose)

The Ambient Sounds UI is built and references files by name in the bundle. Until you add them, each tile shows "Coming Soon" but the UI works.

**Source options:**

- **Easiest (free)**: https://freesound.org — filter by CC0 license. Search: "rain loop", "ocean loop", "forest", "white noise", "brown noise", etc.
- **Best quality (~$50)**: https://www.epidemicsound.com or https://www.pond5.com (one-time license).

**Required files** — drop into `PanicPal/Resources/Audio/` (create folder), add to **CalmNow target** (Build Phases → Copy Bundle Resources):

| File | What |
|---|---|
| `rain.m4a` | Steady rain loop, 60-180s |
| `ocean.m4a` | Ocean waves loop |
| `forest.m4a` | Forest birds + leaves |
| `stream.m4a` | Babbling stream |
| `fire.m4a` | Fireplace crackle |
| `wind.m4a` | Wind through trees |
| `white_noise.m4a` | White noise loop |
| `pink_noise.m4a` | Pink noise loop |
| `brown_noise.m4a` | Brown noise loop |
| `thunder.m4a` | Distant thunder |
| `night.m4a` | Night crickets |
| `cafe.m4a` | Coffee shop ambience |

Format: `.m4a` (AAC) — best size/quality. Aim for 60-180s loops, mono if possible to halve file size. Each ~1-3 MB.

If you ship fewer than all 12, that's fine — the unavailable ones show "Coming Soon" without crashing.

---

## 8. Why Widget + Watch targets need the Xcode wizard

I deliberately did **not** edit `project.pbxproj` to add the Widget Extension or Watch App targets, even though I edited it for the iOS app additions. Reason: those two target types involve ~80 lines each of new pbxproj content (build phases for embed-extension, separate code-signing configs, target dependencies, copy-watch-app build phase) and Xcode 26's wizard handles all of it bulletproof in 4 clicks vs. my hand-editing being a corruption risk. The source files are written and ready — Xcode just needs to add the targets and you point them at the existing folders.

---

## 9. Pre-flight checklist before submitting Build 5

- [ ] RevenueCat key is real (not the `REPLACE_WITH_REAL_KEY` placeholder)
- [ ] All 3 IAPs in App Store Connect are "Ready to Submit"
- [ ] HealthKit capability added (Settings → Apple Health toggle works on device)
- [ ] App Group added to both **CalmNow** and **CalmNowWidget** targets
- [ ] Background Modes → Audio enabled (so ambient sounds keep playing when locked)
- [x] Build number bumped to 5 (already done in pbxproj)
- [ ] Sandbox-test a purchase: Settings → Sign Out of App Store → run app → tap paywall → use a Sandbox Apple ID
- [ ] Verify "Restore Purchases" works
- [ ] Verify Cold Exposure / Body Scan / CBT / Ambient Sounds gated correctly (lock screen shows for free users, opens for premium)
- [ ] Verify widget deep links open the app (long-press widget → tap → app should open to breathing or check-in)

---

## 9. App Review notes (paste into App Store Connect on submission)

> CalmNow is a panic and anxiety relief tool. Build 5 introduces optional Premium subscription with a 7-day free trial.
>
> **All actual panic-relief tools remain FREE forever**: breathing exercises, grounding, emergency contacts, 911/988 shortcut, shake-to-SOS. The paywall only gates depth/library features (CBT thought records, Ambient Sounds, Body Scan, Situation Guides, Cold Exposure timer, full education library) — never crisis tools.
>
> **Test account for paywall**: use any Sandbox Apple ID. Products: calmnow.monthly ($2.99), calmnow.annual ($14.99), calmnow.lifetime ($29.99).
>
> HealthKit usage: writes Mindful Minutes only when user explicitly enables in Settings → Apple Health.

---

## 10. After Build 5 ships

Build 6 features (CBT, Ambient) and Build 7 (Watch) are all in this same submission. If you'd rather phase them, you can:

- Set `entitlement.isPremium = false` and the new entry points (CBT / Ambient) will show with lock badges instead of being hidden — visible but gated. Acceptable for App Review.
- Or remove the new SecondaryToolButtons in `HomeView.swift` to hide them entirely until you're ready.

Open issues / TODOs:
- Reassurance and Education partial-gating (first 5 of 25 cards / first 3 of 10 lessons free) — currently both are still fully free; flip the gating in `ReassuranceView.swift` and `EducationView.swift` if you want.
- Watch ↔ phone session sync via `WatchConnectivity` is not implemented — Watch app is standalone for now (acceptable for v1).
