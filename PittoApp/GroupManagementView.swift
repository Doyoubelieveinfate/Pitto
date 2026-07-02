import SwiftData
import SwiftUI

struct GroupManagementView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GroupMember.createdAt, order: .forward) private var members: [GroupMember]

    @State private var name = ""
    @State private var emoji = "💞"

    var body: some View {
        NavigationStack {
            Form {
                Section("グループ") {
                    Text("v2仕様の最大5人グループに対応しています。1:1ペアの体験を保ちつつ、親友グループへ拡張できます。")
                        .font(.footnote)
                    HStack {
                        Text("残り")
                        Spacer()
                        Text("\(GroupPolicy.remainingSlots(currentCount: members.count))人")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("メンバー追加") {
                    TextField("名前", text: $name)
                        .accessibilityIdentifier("group.name")
                    TextField("絵文字", text: $emoji)
                        .accessibilityIdentifier("group.emoji")
                    Button("追加") {
                        addMember()
                    }
                    .disabled(name.isEmpty || !GroupPolicy.canAddMember(currentCount: members.count))
                }

                Section("メンバー") {
                    if members.isEmpty {
                        Text("まだメンバーはいません")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(members) { member in
                            HStack {
                                Text(member.emoji)
                                VStack(alignment: .leading) {
                                    Text(member.displayName)
                                    Text(member.joinedAt == nil ? "招待待ち" : "参加済み")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if member.isBlocked {
                                    Image(systemName: "hand.raised.fill")
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(members[index])
                            }
                            try? modelContext.save()
                        }
                    }
                }
            }
            .navigationTitle("グループ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
        }
    }

    private func addMember() {
        guard GroupPolicy.canAddMember(currentCount: members.count) else { return }
        modelContext.insert(GroupMember(displayName: name, emoji: emoji))
        try? modelContext.save()
        name = ""
        emoji = "💞"
    }
}
