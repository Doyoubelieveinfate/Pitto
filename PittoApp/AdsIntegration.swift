import Foundation
import SwiftUI

#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif

@MainActor
enum AdsIntegration {
    static func configureIfNeeded(isPlus: Bool) {
        guard AdService.shouldInitializeAds(isPlus: isPlus) else { return }
        #if canImport(GoogleMobileAds)
        MobileAds.shared.start()
        #endif
    }

    static var statusText: String {
        #if canImport(GoogleMobileAds)
        "AdMob SDK is linked"
        #else
        "AdMob SDK is ready to link before submission"
        #endif
    }
}

struct RewardedThemeTrialButton: View {
    var unlock: () -> Void

    var body: some View {
        Button {
            unlock()
        } label: {
            Label("広告を見て1日試す", systemImage: "gift.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .tint(PittoTheme.butter)
    }
}

