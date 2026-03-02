import Foundation
import os
import SwiftData

enum CollectionService {
    static func clearAll(context: ModelContext) throws {
        let log = AppLogger.collection

        let captures = try context.fetch(FetchDescriptor<Capture>())
        log.info("clearAll: fetched \(captures.count) captures to delete")

        guard !captures.isEmpty else {
            log.info("clearAll: nothing to delete")
            return
        }

        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        var fileErrors: [(String, Error)] = []

        for capture in captures {
            let fileURL = docsURL.appendingPathComponent(capture.photoFilename)
            do {
                try FileManager.default.removeItem(at: fileURL)
                log.debug("clearAll: deleted file \(capture.photoFilename)")
            } catch {
                log.warning("clearAll: failed to delete file \(capture.photoFilename): \(error.localizedDescription)")
                fileErrors.append((capture.photoFilename, error))
            }
            context.delete(capture)
        }

        try context.save()
        log.info("clearAll: saved context, deleted \(captures.count) captures (\(fileErrors.count) file errors)")
    }
}
