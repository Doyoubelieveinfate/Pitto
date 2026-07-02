import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        @Bindable var appState = appState

        Group {
            if hasCompletedOnboarding {
                MainPagerView()
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            }
        }
        .sheet(isPresented: $appState.showingPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $appState.showingPairSetup) {
            PairSetupView()
        }
        .sheet(isPresented: $appState.showingThemeGallery) {
            ThemeGalleryView()
        }
        .sheet(isPresented: $appState.showingAnniversarySettings) {
            AnniversarySettingsView()
        }
        .sheet(isPresented: $appState.showingMonthlyReport) {
            MonthlyReportView()
        }
        .sheet(isPresented: $appState.showingGroupManagement) {
            GroupManagementView()
        }
        .sheet(isPresented: $appState.showingVideoCapture) {
            TwoSecondVideoCaptureView()
        }
        .overlay(alignment: .top) {
            if let toast = appState.toast {
                Text(toast)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.thinMaterial)
                    .clipShape(Capsule())
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            appState.toast = nil
                        }
                    }
            }
        }
    }
}
