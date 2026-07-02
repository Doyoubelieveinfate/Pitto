import AppIntents
import SwiftUI
import WidgetKit

struct PittoTimelineEntry: TimelineEntry {
    let date: Date
    let snapshot: PittoWidgetSnapshot
}

struct PittoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PittoTimelineEntry {
        PittoTimelineEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (PittoTimelineEntry) -> Void) {
        completion(PittoTimelineEntry(date: .now, snapshot: SharedWidgetStore.readSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PittoTimelineEntry>) -> Void) {
        let snapshot = SharedWidgetStore.readSnapshot()
        let entry = PittoTimelineEntry(date: .now, snapshot: snapshot)
        let refresh = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now.addingTimeInterval(900)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }
}

struct PittoLatestPhotoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: PittoConstants.widgetKind, provider: PittoTimelineProvider()) { entry in
            LatestPhotoWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Pitto Photo")
        .description("ペアから届いた最新写真とリアクションを表示します。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge])
    }
}

struct PittoLockScreenWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "\(PittoConstants.widgetKind).lock", provider: PittoTimelineProvider()) { entry in
            LockScreenWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Pitto Count")
        .description("記念日カウントと新着状態をロック画面に表示します。")
        .supportedFamilies([.accessoryRectangular])
    }
}

struct LatestPhotoWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PittoTimelineEntry

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            widgetImage
                .overlay(alignment: .topLeading) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(entry.snapshot.senderEmoji) \(entry.snapshot.senderName)")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                        if let anniversaryText = entry.snapshot.anniversaryText, family != .systemSmall {
                            Text(anniversaryText)
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                        }
                        if family != .systemSmall {
                            Text("Mood \(entry.snapshot.moodEmoji)")
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(8)
                }

            Button(intent: SendHeartReactionIntent()) {
                Text(entry.snapshot.lastReaction ?? "❤️")
                    .font(.title3)
                    .frame(width: 42, height: 42)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(radius: 4)
            }
            .buttonStyle(.plain)
            .padding(8)
        }
    }

    private var widgetImage: some View {
        Group {
            if let fileName = entry.snapshot.imageFileName,
               let image = UIImage(contentsOfFile: SharedWidgetStore.widgetImageURL(fileName: fileName).path) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [WidgetPalette.peach.opacity(0.75), WidgetPalette.mint.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                VStack(spacing: 6) {
                    Image(systemName: "person.2.badge.plus")
                        .font(.title)
                    Text("ペアを招待")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(.white)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private enum WidgetPalette {
    static let peach = Color(red: 1.0, green: 0.35, blue: 0.48)
    static let mint = Color(red: 0.59, green: 0.83, blue: 0.70)
}

struct LockScreenWidgetView: View {
    let entry: PittoTimelineEntry

    var body: some View {
        HStack {
            Text(entry.snapshot.senderEmoji)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.snapshot.anniversaryText ?? entry.snapshot.relativeTimeText)
                    .font(.headline)
                Text(entry.snapshot.lastReaction.map { "最新リアクション \($0)" } ?? "Pitto")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct SendHeartReactionIntent: AppIntent {
    static let title: LocalizedStringResource = "ハートを送る"
    static let description = IntentDescription("ペア写真にハートリアクションを返します。")

    func perform() async throws -> some IntentResult {
        var snapshot = SharedWidgetStore.readSnapshot()
        snapshot.lastReaction = "❤️"
        snapshot.updatedAt = .now
        try? SharedWidgetStore.writeSnapshot(snapshot)
        return .result()
    }
}

#Preview(as: .systemSmall) {
    PittoLatestPhotoWidget()
} timeline: {
    PittoTimelineEntry(date: .now, snapshot: .placeholder)
}
