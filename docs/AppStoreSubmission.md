# App Store Submission Notes

## App Metadata Draft

Name: `Pitto`

Apple ID: `6786603001`

Bundle ID: `com.doyoubelieveinfate.pitto`

SKU: `pitto-ios-1`

Uploaded build: `1 (1.0)`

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
- Account deletion removes local data immediately and should be paired with CloudKit deletion verification before release.

## Reviewer Test Account

No custom account is required. iCloud sign-in is required for pair sharing.

## Current App Store Connect Blockers

- App Review contact phone number is required and must be entered manually in international format.
- 6.5-inch App Store screenshots are still required.
- App privacy, age rating, subscriptions, and production AdMob IDs must be completed in the account UI before pressing the final review submission button.
