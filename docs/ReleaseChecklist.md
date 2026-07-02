# Release Checklist

## Apple Developer

- [x] Set Team ID `YCWQR39M6L` in generated Xcode project settings.
- [x] Register bundle IDs:
  - `com.doyoubelieveinfate.pitto`
  - `com.doyoubelieveinfate.pitto.widget`
  - `com.doyoubelieveinfate.pitto.notification-service`
- [x] Register App Group: `group.com.doyoubelieveinfate.pitto`.
- [x] Register iCloud container: `iCloud.com.doyoubelieveinfate.pitto`.
- [x] Enable CloudKit, Push Notifications, App Groups, Associated Domains, NFC, and In-App Purchase on the main App ID.
- [x] Assign `group.com.doyoubelieveinfate.pitto` to app, widget, and notification-service App IDs.
- [x] Confirm App Store export signs with production push entitlement.

## CloudKit

- [ ] Create `PairZone` schema through the app or CloudKit Console.
- [ ] Confirm CKShare invite creation on device A.
- [ ] Accept invite on device B.
- [ ] Confirm pair data appears in the shared private database.
- [ ] Confirm unlink/block/delete clears widget snapshot and queues CloudKit deletion.

## App Store Connect

- [x] Create app record `Pitto` (`6786603001`) with Bundle ID `com.doyoubelieveinfate.pitto` and SKU `pitto-ios-1`.
- [x] Upload build `4 (1.0)` to App Store Connect.
- [x] Select build `4 (1.0)` on the iOS 1.0 version page.
- [x] Save App Review contact phone number in international format: `+819039942930`.
- [x] Create subscription group `Pitto Plus`.
- [x] Create products:
  - `pitto.plus.monthly`
  - `pitto.plus.yearly`
- [x] Configure monthly price: JPY 480.
- [x] Configure yearly price: JPY 3,600.
- [x] Remove launch introductory-offer claims until offers are configured in App Store Connect.
- [ ] Optional: configure offer codes for creator seeding after subscription review/approval.
- [x] Add app privacy answers matching the in-app privacy policy.
- [x] Add age rating: 12+ target.
- [x] Set app price to free and availability to all App Store territories.
- [x] Save content rights declaration for user-provided/third-party content.
- [x] Add iOS 1.0 with build `4 (1.0)` to the App Review draft.
- [ ] Press the final `審査へ提出` button when the account owner is ready.
- [x] Add support contact: `support@yukimorikawa.com`.
- [x] Add support, privacy, and terms URLs:
  - `https://doyoubelieveinfate.github.io/Pitto/support.html`
  - `https://doyoubelieveinfate.github.io/Pitto/privacy.html`
  - `https://doyoubelieveinfate.github.io/Pitto/terms.html`

## Ads

- [x] Keep production launch build free of ATT prompts until ad serving is configured.
- [ ] Replace test AdMob IDs with production AdMob app/ad unit IDs after the AdMob app exists.
- [ ] Link Google Mobile Ads SDK package only if the production app will serve AdMob ads at launch.
- [ ] Confirm Plus users skip ad initialization if ads are enabled.
- [ ] If a future build uses tracking, add ATT and update App Store privacy answers before upload.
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
- [ ] Subscription purchase, renewal, cancellation, and restore all work in Sandbox.
- [ ] Report, block, unlink, and account deletion work and are reflected in CloudKit.
- [ ] VoiceOver can complete capture to send.
- [ ] Reduce Motion simplifies send animation.
- [ ] Group management caps members at 5.
- [ ] 2-second video is rejected above 2 seconds or 2MB.
- [ ] Monthly report share card renders with watermark.

## Store Assets

- [x] 1024px App Icon included.
- [x] Marketing-led icon source saved in `app-store-assets/icon-marketing/`.
- [x] 6.9-inch screenshots in `app-store-assets/screenshots/iphone-69/`.
- [x] 6.5-inch screenshots in `app-store-assets/screenshots/iphone-65/`.
- [ ] 5.5-inch screenshots if required by current App Store Connect.
- [ ] Optional preview video showing send-to-widget flow.
- [x] Review notes explain iCloud two-device flow and provide subscription product IDs.
- [x] GitHub Pages legal URLs are configured.
