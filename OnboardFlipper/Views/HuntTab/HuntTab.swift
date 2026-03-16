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
            .navigationTitle("Need More Photos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(remaining) left")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    static let anotherCastleList: [HuntItem] = [
        HuntItem(table: "Avatar", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Black Rose", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Cirqus Voltaire", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Congo", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Dune", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Dungeons and Dragons", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Elton John", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Elvira's House of Horrors", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Firepower II", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Ghostbusters", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Gorgar", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Guardians of the Galaxy", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "James Bond 007 60th Anniversary", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Pokémon", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Popeye", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Safe Cracker", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Star Wars (Data East)", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Super Mario Bros.", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Teenage Mutant Ninja Turtles", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Terminator 2: Judgment Day", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "The Phantom of the Opera", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Theatre of Magic", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Ultraman", currentPhotos: 1, photosNeeded: 2),
        HuntItem(table: "Willy Wonka & The Chocolate Factory", currentPhotos: 1, photosNeeded: 2),
    ]
}
