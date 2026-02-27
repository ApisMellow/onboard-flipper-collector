import Foundation
import SwiftData

enum CollectionService {
    static func clearAll(context: ModelContext) {
        do {
            let captures = try context.fetch(FetchDescriptor<Capture>())
            let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            for capture in captures {
                let fileURL = docsURL.appendingPathComponent(capture.photoFilename)
                try? FileManager.default.removeItem(at: fileURL)
                context.delete(capture)
            }
            try context.save()
        } catch {
            print("Failed to clear collection: \(error)")
        }
    }
}
