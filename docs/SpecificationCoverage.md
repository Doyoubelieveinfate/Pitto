# Specification Coverage

Source: `仕様書_ペア写真ウィジェット_Pitto.md` v1.0, 2026-06-12.

## Functional Requirements

| ID | Requirement | Status | Evidence |
|---|---|---|---|
| F-01 | Pair invite and pairing via CKShare URL / QR | Implemented boundary, external verification required | `PairSetupView`, `CloudPairService`, QR generation/scanner, CKShare acceptance hook. Needs signed iCloud container and two real devices. |
| F-02 | Capture and send within 3 taps | Implemented | `CameraHomeView`, `CameraPicker`, `PhotoEditorView`, UI test `testCaptureEditSendHistorySettingsScenario`. |
| F-03 | Doodle and text overlay | Implemented | Six-color drawing canvas, caption field, rendered composite image. |
| F-04 | Home-screen widget S/M/L with interactive reaction | Implemented boundary | `PittoLatestPhotoWidget`, `SendHeartReactionIntent`. Real widget refresh requires App Group provisioning. |
| F-05 | History grid with free limits | Implemented | `HistoryView`, `HistoryAccessPolicy`, unit tests for 30-day/100-photo limits. |
| F-06 | Emoji reactions | Implemented | `PhotoDetailView`, widget heart intent, `ReactionDebouncer` unit test. |
| F-07 | Nudge notification once per hour | Implemented | Home nudge action, `NotificationCoordinator`, `NudgeRateLimiter` unit test. |
| F-08 | Anniversary/day count | Implemented | `AnniversarySettingsView`, widget snapshot support. |
| F-09 | Widget customization | Implemented | `ThemeGalleryView`, free/Plus locks, widget snapshot frame name. |
| F-10 | Subscription paywall | Implemented and App Store Connect configured | `SubscriptionStoreView`, product IDs, restore, offer code redemption. App Store Connect products `pitto.plus.monthly` and `pitto.plus.yearly` are created, priced, and included in the review draft. Launch build does not claim an introductory offer. |
| F-11 | Ads | Implemented placement + SDK boundary | Free history native slot, daily/rewarded entry point, Plus skip path. Launch build does not link AdMob or request ATT; final AdMob app/ad unit IDs remain account-side setup if ads are enabled later. |
| F-12 | Report, block, unlink, delete account/data | Implemented local + queue boundary | `PhotoDetailView` report/delete, `SettingsView` block/unpair/account delete. CloudKit remote deletion requires signed container verification. |
| F-13 | Monthly pair report | Implemented | `MonthlyReportView`, share text/card UI, `MonthlyPairReport` unit test. |
| F-14 | 2-second video / Live Photo | Implemented for 2-second video, Live Photo boundary documented | `TwoSecondVideoCaptureView`, `PhotoStore.saveVideo`, `VideoPolicy`. Live Photo capture remains device/API verification. |
| F-15 | Mood status | Implemented | `moodEmoji` setting and widget snapshot display. |
| F-16 | Groups up to 5 | Implemented local model/UI | `GroupMember`, `GroupManagementView`, `GroupPolicy` unit test. CloudKit multi-participant sharing requires device verification. |
| F-17 | Multilingual | Resource support implemented | `CFBundleLocalizations`, `InfoPlist.strings`, and core `Localizable.strings` for ja/en/ko/zh-Hant. |

## Screens

| Screen | Status |
|---|---|
| S-01 Onboarding | Implemented and UI-tested. |
| S-02 Pair setup | Implemented with invite URL, QR display/read, waiting/accept local state. |
| S-03 Camera/Home | Implemented. |
| S-04 Edit | Implemented. |
| S-05 Send animation | Implemented with Reduce Motion simplification. |
| S-06 History | Implemented with Plus lock and ad slot. |
| S-07 Photo detail | Implemented with reactions, save, report, delete. |
| S-08 Theme gallery | Implemented. |
| S-09 Anniversary settings | Implemented. |
| S-10 Paywall | Implemented with StoreKit 2 view, comparison table, offer code, restore. |
| S-11 Settings | Implemented. |

## Local Test Evidence

- Debug Simulator tests: passing.
- Unit tests: 10/10 passed.
- UI scenario tests: 5/5 passed.
- Unit/UI scenario tests cover business rules, widget snapshots, onboarding, camera/edit/send/history/settings, pair invite, paywall entry, group management, and monthly report.

## Remaining Account-Side Completion

These items cannot be completed from an unsigned local Simulator alone:

- Production App Store signing, export, and upload are complete for build 4.
- CloudKit CKShare flow on two iCloud-signed-in devices.
- Widget update timing on the receiver device.
- StoreKit Sandbox purchase/renew/cancel/restore verification.
- Optional introductory offers / offer codes after App Store Connect enables the desired offer setup for the reviewed subscription group.
- AdMob production app and ad unit IDs if ads are enabled in a later build.
- Final App Store Connect submit action.
