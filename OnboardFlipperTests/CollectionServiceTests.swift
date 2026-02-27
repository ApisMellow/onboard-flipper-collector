import Testing
import Foundation
import SwiftData
@testable import OnboardFlipper

@Test func clearAllDeletesAllCapturesFromContext() throws {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: Capture.self, configurations: config)
    let context = ModelContext(container)

    // Insert test captures
    context.insert(Capture(photoFilename: "a.jpeg", label: "Table1", modelLabel: "Table1", confidence: 0.9))
    context.insert(Capture(photoFilename: "b.jpeg", label: "Table2", modelLabel: "Table2", confidence: 0.8))
    context.insert(Capture(photoFilename: "c.jpeg", label: "Table1", modelLabel: "Table3", confidence: 0.6))
    try context.save()

    let beforeCount = try context.fetchCount(FetchDescriptor<Capture>())
    #expect(beforeCount == 3)

    // This function doesn't exist yet — should fail
    CollectionService.clearAll(context: context)

    let afterCount = try context.fetchCount(FetchDescriptor<Capture>())
    #expect(afterCount == 0)
}

@Test func clearAllOnEmptyCollectionDoesNothing() throws {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: Capture.self, configurations: config)
    let context = ModelContext(container)

    // No captures inserted — should not crash
    CollectionService.clearAll(context: context)

    let count = try context.fetchCount(FetchDescriptor<Capture>())
    #expect(count == 0)
}
