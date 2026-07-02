# Pitto

Pitto is an iOS 17+ native SwiftUI app for a 1:1 pair photo widget experience. A user captures a photo, adds a small doodle or caption, and sends it to a partner's home-screen widget.

## Project

- App: `Pitto`
- Widget extension: `PittoWidgetExtension`
- Notification service extension: `PittoNotificationService`
- Local shared code: `SharedKit`
- Tests: `PittoTests`, `PittoUITests`

Regenerate the Xcode project after adding or removing source files:

```sh
ruby scripts/generate_xcodeproj.rb
```

## Local Verification

Use Xcode 26.5+.

```sh
xcodebuild -project Pitto.xcodeproj -scheme Pitto -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 17' build CODE_SIGNING_ALLOWED=NO
xcodebuild -project Pitto.xcodeproj -scheme Pitto -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 17' test CODE_SIGNING_ALLOWED=NO
xcodebuild -project Pitto.xcodeproj -scheme Pitto -configuration Release -destination 'platform=iOS Simulator,name=iPhone 17' build CODE_SIGNING_ALLOWED=NO
```

## External Release Requirements

Before App Store submission, configure the Apple Developer and App Store Connect items in `docs/ReleaseChecklist.md` and `docs/AppStoreSubmission.md`.

CloudKit sharing, push notifications, StoreKit products, AdMob IDs, legal URLs, and two-device widget sync cannot be fully proven in this local unsigned Simulator environment.

## App Store Metadata

Draft metadata is in `metadata/app_store_connect.json` and `docs/AppStoreSubmission.md`.

Legal pages for GitHub Pages are in `docs/index.html`, `docs/privacy.html`, `docs/terms.html`, and `docs/support.html`.
