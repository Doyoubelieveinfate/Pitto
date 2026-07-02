import SwiftUI

struct ThemeGalleryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @AppStorage("selectedFrameName") private var selectedFrameName = "peach"
    @AppStorage("activePlan") private var activePlanRaw = PittoPlan.free.rawValue

    private var activePlan: PittoPlan {
        PittoPlan(rawValue: activePlanRaw) ?? .free
    }

    private let columns = [
        GridItem(.adaptive(minimum: 120), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SectionHeader(
                        title: "着せ替え",
                        subtitle: "ウィジェットのフレーム、推し色、雰囲気を選べます。"
                    )

                    widgetPreview

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(PittoTheme.frameOptions) { frame in
                            Button {
                                if frame.plusOnly && !activePlan.isPlus {
                                    appState.showingPaywall = true
                                } else {
                                    selectedFrameName = frame.name
                                }
                            } label: {
                                VStack(spacing: 8) {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(frame.color)
                                        .frame(height: 76)
                                        .overlay {
                                            if frame.plusOnly && !activePlan.isPlus {
                                                Image(systemName: "lock.fill")
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                    Text(frame.title)
                                        .font(.subheadline.weight(.semibold))
                                    if selectedFrameName == frame.name {
                                        Label("選択中", systemImage: "checkmark.circle.fill")
                                            .font(.caption)
                                            .foregroundStyle(PittoTheme.peach)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(10)
                                .background(PittoTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if !activePlan.isPlus {
                        RewardedThemeTrialButton {
                            selectedFrameName = "sakura"
                        }
                    }
                }
                .padding()
            }
            .pittoScreenBackground()
            .navigationTitle("着せ替え")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
        }
    }

    private var widgetPreview: some View {
        PittoCard {
            HStack(spacing: 14) {
                Image("SamplePairPhoto")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 112, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(currentFrame.color, lineWidth: 8)
                    )
                VStack(alignment: .leading, spacing: 6) {
                    Text("ホーム画面プレビュー")
                        .font(.headline)
                    Text("右下のハートをタップすると、アプリを開かずにリアクションできます。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var currentFrame: WidgetFrame {
        PittoTheme.frameOptions.first(where: { $0.name == selectedFrameName }) ?? PittoTheme.frameOptions[0]
    }
}
