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

    // Tables at Another Castle: Arcade Edition (Edmonds) minus those with >4 training photos
    // Sorted by current photo count ascending (highest priority first)
    static let anotherCastleList: [HuntItem] = [
        HuntItem(table: "Captain Fantastic", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Dragon", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Eight Ball", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Firepower", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Game of Thrones", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Jurassic Park", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Monopoly", currentPhotos: 0, photosNeeded: 5),
        HuntItem(table: "Bride of Pinbot", currentPhotos: 1, photosNeeded: 4),
        HuntItem(table: "Medieval Madness", currentPhotos: 1, photosNeeded: 4),
        HuntItem(table: "Teenage Mutant Ninja Turtles", currentPhotos: 1, photosNeeded: 4),
        HuntItem(table: "The Sopranos", currentPhotos: 1, photosNeeded: 4),
        HuntItem(table: "Cactus Canyon", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "Godzilla", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "King Kong", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "Pulp Fiction", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "RollerCoaster Tycoon", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "Spider-Man", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "The Addams Family", currentPhotos: 2, photosNeeded: 3),
        HuntItem(table: "Jaws", currentPhotos: 3, photosNeeded: 2),
        HuntItem(table: "Monster Bash", currentPhotos: 3, photosNeeded: 2),
        HuntItem(table: "Dungeons & Dragons", currentPhotos: 4, photosNeeded: 1),
    ]
}
