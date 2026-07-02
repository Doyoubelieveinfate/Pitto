import SwiftData
import SwiftUI

struct MonthlyReportView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \PittoPhoto.createdAt, order: .reverse) private var photos: [PittoPhoto]
    @AppStorage("partnerName") private var partnerName = "たいせつな人"
    @AppStorage("partnerEmoji") private var partnerEmoji = "💞"

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                reportCard

                ShareLink(item: renderedShareText) {
                    Label("ストーリーズ用に共有", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(PittoTheme.peach)

                Text("画像カード生成はApp内で完結し、透かし付きの共有文を出します。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding()
            .pittoScreenBackground()
            .navigationTitle("ふたりレポ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private var report: MonthlyPairReport {
        let calendar = Calendar.current
        let currentMonthPhotos = photos.filter { calendar.isDate($0.createdAt, equalTo: .now, toGranularity: .month) }
        let incoming = currentMonthPhotos.filter(\.isIncoming).count
        let sent = currentMonthPhotos.count - incoming
        let reactions = currentMonthPhotos.flatMap(\.reactions)
        let mostUsed = Dictionary(grouping: reactions, by: { $0 })
            .max { $0.value.count < $1.value.count }?.key ?? "❤️"
        return MonthlyPairReport(sentCount: sent, receivedCount: incoming, mostUsedReaction: mostUsed, streakDays: streakDays(from: photos))
    }

    private var reportCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(partnerEmoji)
                    .font(.largeTitle)
                VStack(alignment: .leading) {
                    Text("今月のふたりレポ")
                        .font(.title.weight(.bold))
                    Text("with \(partnerName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 10) {
                stat("送信", "\(report.sentCount)")
                stat("受信", "\(report.receivedCount)")
                stat("連続", "\(report.streakDays)日")
            }

            Text("最多リアクション \(report.mostUsedReaction)")
                .font(.headline)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(PittoTheme.butter.opacity(0.45))
                .clipShape(Capsule())

            Text("Pitto")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(20)
        .background(
            LinearGradient(colors: [PittoTheme.softBackground, PittoTheme.mint.opacity(0.22)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(.white.opacity(0.7), lineWidth: 1))
    }

    private var renderedShareText: String {
        "\(report.shareTitle)\n\(report.shareSummary)\n#Pitto"
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func streakDays(from photos: [PittoPhoto]) -> Int {
        let calendar = Calendar.current
        let days = Set(photos.map { calendar.startOfDay(for: $0.createdAt) })
        var count = 0
        var day = calendar.startOfDay(for: .now)
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }
}

