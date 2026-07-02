import SwiftUI

struct MainPagerView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        NavigationStack {
            TabView(selection: $appState.selectedPane) {
                HistoryView()
                    .tag(0)
                CameraHomeView()
                    .tag(1)
                SettingsView()
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .bottom)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Picker("画面", selection: $appState.selectedPane) {
                        Image(systemName: "clock").tag(0)
                        Image(systemName: "camera.fill").tag(1)
                        Image(systemName: "gearshape.fill").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 168)
                    .accessibilityIdentifier("main.panePicker")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        appState.showingPairSetup = true
                    } label: {
                        Image(systemName: "person.2.badge.plus")
                    }
                    .accessibilityLabel("ペアを招待")
                    .accessibilityIdentifier("toolbar.invite")
                }
            }
        }
    }
}

