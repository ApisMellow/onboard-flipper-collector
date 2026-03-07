import SwiftUI

struct HuntItem: Identifiable {
    let id = UUID()
    let table: String
    let currentPhotos: Int
    let photosNeeded: Int
    var isDone: Bool = false
}

struct HuntTab: View {
    @State private var items: [HuntItem] = Self.anotherCastleList

    private var remaining: Int { items.filter { !$0.isDone }.count }

    var body: some View {
        NavigationStack {
            List($items) { $item in
                Button {
                    item.isDone.toggle()
                } label: {
                    HStack {
                        Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(item.isDone ? .green : .secondary)
                            .font(.title3)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.table)
                                .font(.headline)
                                .strikethrough(item.isDone)
                                .foregroundStyle(item.isDone ? .secondary : .primary)
                            Text(item.currentPhotos == 0 ? "No photos yet" : "\(item.currentPhotos) photo\(item.currentPhotos == 1 ? "" : "s") — need \(item.photosNeeded) more")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                }
                .listRowBackground(item.isDone ? Color(.systemGray6) : nil)
            }
            .navigationTitle("Another Castle")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(remaining) left")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    static let anotherCastleList: [HuntItem] = []
}
