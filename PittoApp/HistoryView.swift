import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(AppState.self) private var appState
    @Query(sort: \PittoPhoto.createdAt, order: .reverse) private var photos: [PittoPhoto]
    @AppStorage("activePlan") private var activePlanRaw = PittoPlan.free.rawValue
    @State private var selectedPhoto: PittoPhoto?

    private let columns = [
        GridItem(.adaptive(minimum: 106), spacing: 8)
    ]

    private var activePlan: PittoPlan {
        PittoPlan(rawValue: activePlanRaw) ?? .free
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(
                    title: "履歴",
                    subtitle: activePlan.isPlus ? "すべての思い出を保存中" : "無料プランは30日・100枚まで見られます"
                )

                if photos.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                            let locked = HistoryAccessPolicy.isLocked(createdAt: photo.createdAt, indexFromNewest: index, plan: activePlan)
                            PhotoGridCell(photo: photo, locked: locked)
                                .onTapGesture {
                                    if locked {
                                        appState.showingPaywall = true
                                    } else {
                                        selectedPhoto = photo
                                    }
                                }
                        }
                    }
                }

                NativeAdCard(isPlus: activePlan.isPlus)
            }
            .padding()
            .padding(.bottom, 48)
        }
        .pittoScreenBackground()
        .navigationTitle("履歴")
        .sheet(item: $selectedPhoto) { photo in
            PhotoDetailView(photo: photo)
        }
    }

    private var emptyState: some View {
        PittoCard {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "photo.stack")
                    .font(.largeTitle)
                    .foregroundStyle(PittoTheme.peach)
                Text("まだ写真がありません")
                    .font(.headline)
                Text("中央のカメラ画面から1枚送ると、ここに月別の思い出として残ります。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityIdentifier("history.empty")
    }
}

struct PhotoGridCell: View {
    var photo: PittoPhoto
    var locked: Bool

    var body: some View {
        ZStack {
            if let image = PhotoStore.loadImage(fileName: photo.imageFileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.secondary.opacity(0.18)
                Image(systemName: "photo")
                    .foregroundStyle(.secondary)
            }

            if locked {
                Rectangle()
                    .fill(.ultraThinMaterial)
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
            }

            if photo.mediaKind == .twoSecondVideo {
                Image(systemName: "play.circle.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .shadow(radius: 4)
            }
        }
        .frame(height: 132)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(locked ? "Plus限定の写真" : "\(photo.senderName)の写真")
    }
}

struct PhotoDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var photo: PittoPhoto

    private let reactions = ["❤️", "😂", "🥹", "😳", "👍", "🌸"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let image = PhotoStore.loadImage(fileName: photo.imageFileName) {
                        ZStack {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            if photo.mediaKind == .twoSecondVideo {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 56))
                                    .foregroundStyle(.white)
                                    .shadow(radius: 6)
                            }
                        }
                    }

                    if !photo.caption.isEmpty {
                        Text(photo.caption)
                            .font(.title3.weight(.semibold))
                    }

                    HStack {
                        Text("\(photo.senderEmoji) \(photo.senderName)")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text(photo.createdAt, style: .date)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    reactionBar

                    if !photo.reactions.isEmpty {
                        Text(photo.reactions.joined(separator: " "))
                            .font(.title2)
                            .padding(.vertical, 4)
                    }
                }
                .padding()
            }
            .navigationTitle("写真")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("保存") {
                            saveToLibrary()
                        }
                        Button("通報") {
                            photo.reportReason = "user_reported"
                            try? modelContext.save()
                        }
                        Button("削除", role: .destructive) {
                            deletePhoto()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }

    private var reactionBar: some View {
        HStack {
            ForEach(reactions, id: \.self) { emoji in
                Button {
                    photo.appendReaction(emoji)
                    try? modelContext.save()
                } label: {
                    Text(emoji)
                        .font(.title2)
                        .frame(width: 42, height: 42)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("\(emoji)でリアクション")
            }
        }
    }

    private func saveToLibrary() {
        guard let image = PhotoStore.loadImage(fileName: photo.imageFileName) else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }

    private func deletePhoto() {
        try? FileManager.default.removeItem(at: PhotoStore.photoURL(fileName: photo.imageFileName))
        if let videoFileName = photo.videoFileName {
            try? FileManager.default.removeItem(at: PhotoStore.photoURL(fileName: videoFileName))
        }
        modelContext.delete(photo)
        try? modelContext.save()
        dismiss()
    }
}
