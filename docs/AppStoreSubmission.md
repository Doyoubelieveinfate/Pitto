# App Store Submission Notes

## App Metadata Draft

Name: `Pitto`

Apple ID: `6786603001`

Bundle ID: `com.doyoubelieveinfate.pitto`

SKU: `pitto-ios-1`

Uploaded build: `4 (1.0)`

Selected build for iOS 1.0: `4 (1.0)`

Subtitle: `ふたりの写真がホーム画面に届く`

Promotional text:

`撮った写真を、たいせつな人のホーム画面へ。Pittoはカップルや親友のための写真ウィジェットです。`

Description:

`Pittoは、恋人や親友と写真を送り合えるiPhone向け写真ウィジェットアプリです。カメラで撮って、ひとことや落書きを添えて送るだけ。相手のホーム画面ウィジェットに最新の写真が届き、ハートリアクションもウィジェットから返せます。記念日カウント、機嫌ステータス、履歴、着せ替え、2秒動画、ふたりレポ、Plus機能にも対応しています。`

Keywords:

`ウィジェット,写真,カップル,親友,ホーム画面,記念日,共有,CloudKit,着せ替え`

Support URL:

`https://doyoubelieveinfate.github.io/Pitto/support.html`

Privacy Policy URL:

`https://doyoubelieveinfate.github.io/Pitto/privacy.html`

Support email:

`support@yukimorikawa.com`

App Review contact phone:

`+819039942930`

## App Icon

Marketing-led icon asset:

`app-store-assets/icon-marketing/pitto-app-icon-1024.png`

The icon uses two photo-widget tiles, warm coral/aqua contrast, and a central shared-heart signal so the app communicates "pair photo widget" at small App Store sizes without relying on text.

## Screenshot Assets

Uploaded iPhone screenshots:

`app-store-assets/screenshots/iphone-69/`

Fallback 6.5-inch set:

`app-store-assets/screenshots/iphone-65/`

Set order:

1. Home camera-to-widget flow
2. Pair setup
3. Widget theme gallery
4. Pitto Plus
5. Settings and safety controls

## Review Notes

This app uses iCloud CloudKit sharing for a 1:1 pair. To review the full flow, use two iCloud-signed-in iPhones:

1. Install Pitto on both devices.
2. Complete onboarding.
3. On device A, open pair setup and create an invite.
4. Share the invite URL or QR with device B.
5. Accept the CloudKit share on device B.
6. Send a photo from device A.
7. Add the Pitto widget on device B and confirm the latest photo appears.

Subscriptions are implemented with StoreKit 2 product IDs:

- `pitto.plus.monthly`
- `pitto.plus.yearly`

Offer code redemption is available from the Plus screen.

## Privacy Summary

- Photos are shared only through the user's iCloud private/shared database.
- No face recognition, location upload, contacts upload, or AI API calls.
- Local app group cache is used for widget display.
- Build `4` does not include `NSUserTrackingUsageDescription` and does not request App Tracking Transparency.
- Privacy manifest declares no tracking and no collected data types; App Store privacy should be answered as no tracking.
- Account deletion removes local data immediately. CloudKit shared data deletion and support requests are handled through in-app deletion/report flows and `support@yukimorikawa.com`.

## Reviewer Test Account

No custom account is required. iCloud sign-in is required for pair sharing.

## Current App Store Connect Status

- iOS 1.0 is in the App Review draft as `1.0 (4)`.
- The final `審査へ提出` button is visible in App Store Connect and is the only remaining manual action.
- 6.5-inch screenshots are uploaded in the intended order: `01-home`, `02-pair`, `03-theme`, `04-plus`, `05-settings`.
- Privacy Policy URL is saved in App Store Connect.
- App privacy answers are published as no tracking and no collected data.
- App price is set to free and availability is enabled for all 175 territories.
- App content rights declaration is saved as using or displaying third-party/user-provided content.
- App Review contact is saved with `support@yukimorikawa.com` and `+819039942930`.
- Subscription group `Pitto Plus` is created and linked to the version.
- Products `pitto.plus.monthly` and `pitto.plus.yearly` are created, priced, and included in the review draft.
- No launch introductory offer is configured or claimed in the app text/screenshots. Offers can be configured after App Store Connect exposes the offer setup path for the approved subscription group.
- Production AdMob is intentionally not enabled for this launch build; ATT was removed to keep the App Store privacy declaration accurate.

## Final Verification

- `xcodebuild test`: succeeded on iPhone 17 Simulator.
- Unit tests: 10/10 passed.
- UI scenario tests: 5/5 passed.
- App Store export: build `4`, Cloud Managed Apple Distribution.
- App Store upload: build `4` uploaded successfully and selected in the iOS 1.0 review draft.
