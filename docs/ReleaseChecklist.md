# Release Checklist

## Apple Developer

- [ ] Set the final Team ID in `Pitto.xcodeproj` or Xcode signing settings.
- [ ] Register bundle IDs:
  - `com.doyoubelieveinfate.pitto`
  - `com.doyoubelieveinfate.pitto.widget`
  - `com.doyoubelieveinfate.pitto.notification-service`
- [ ] Register App Group: `group.com.doyoubelieveinfate.pitto`.
- [ ] Register iCloud container: `iCloud.com.doyoubelieveinfate.pitto`.
- [ ] Enable CloudKit, iCloud Documents if required by review, Push Notifications, App Groups.
- [ ] Switch `aps-environment` to production for release signing.

## CloudKit

- [ ] Create `PairZone` schema through the app or CloudKit Console.
- [ ] Confirm CKShare invite creation on device A.
- [ ] Accept invite on device B.
- [ ] Confirm pair data appears in the shared private database.
- [ ] Confirm unlink/block/delete clears widget snapshot and queues CloudKit deletion.

## App Store Connect

- [ ] Create subscription group `Pitto Plus`.
- [ ] Create products:
  - `pitto.plus.monthly`
  - `pitto.plus.yearly`
- [ ] Configure monthly price: JPY 480.
- [ ] Configure yearly price: JPY 3,600.
- [ ] Configure 7-day introductory trial.
- [ ] Configure offer codes for creator seeding.
- [ ] Add app privacy answers matching the in-app privacy policy.
- [ ] Add age rating: 12+ target.
- [ ] Add support contact: `support@yukimorikawa.com`.
- [ ] Add support, privacy, and terms URLs:
  - `https://doyoubelieveinfate.github.io/Pitto/support.html`
  - `https://doyoubelieveinfate.github.io/Pitto/privacy.html`
  - `https://doyoubelieveinfate.github.io/Pitto/terms.html`

## Ads

- [ ] Replace test AdMob IDs with production AdMob app/ad unit IDs after the AdMob app exists.
- [ ] Link Google Mobile Ads SDK package if the production app will serve AdMob ads at launch.
- [ ] Confirm Plus users skip ad initialization.
- [ ] Confirm ATT denied path still shows non-personalized ads.
- [ ] Keep camera screen ad-free.

## Device Scenario Tests

- [ ] Fresh install onboarding on iPhone A.
- [ ] Fresh install onboarding on iPhone B.
- [ ] A creates CKShare invite and shares via LINE/ShareLink.
- [ ] B accepts invite and pair status updates.
- [ ] A captures, edits, and sends a photo.
- [ ] B's widget updates within 60 seconds.
- [ ] B taps widget heart and A receives reaction.
- [ ] Airplane mode send queues locally and retries after network returns.
- [ ] Free user 31-day/100-photo history locks and paywall unlocks after Sandbox purchase.
- [ ] Trial start, renewal, cancellation, restore all work in Sandbox.
- [ ] Report, block, unlink, and account deletion work and are reflected in CloudKit.
- [ ] VoiceOver can complete capture to send.
- [ ] Reduce Motion simplifies send animation.
- [ ] Group management caps members at 5.
- [ ] 2-second video is rejected above 2 seconds or 2MB.
- [ ] Monthly report share card renders with watermark.

## Store Assets

- [ ] 1024px App Icon included.
- [ ] 6.7-inch screenshots.
- [ ] 6.5-inch screenshots if required by current App Store Connect.
- [ ] 5.5-inch screenshots if required by current App Store Connect.
- [ ] Optional preview video showing send-to-widget flow.
- [ ] Review notes explain iCloud two-device flow and provide Sandbox subscription test steps.
- [ ] GitHub Pages legal URLs are live.
