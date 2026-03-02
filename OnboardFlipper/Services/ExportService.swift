import Foundation
import os
import UIKit

enum ExportService {
    static func generateCSV(from captures: [Capture]) -> String {
        var csv = "filename,label\n"
        for capture in captures {
            csv += "\(capture.photoFilename),\(capture.label)\n"
        }
        return csv
    }

    static func exportBundle(captures: [Capture]) throws -> URL {
        let fm = FileManager.default
        let docsURL = fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let exportDir = fm.temporaryDirectory.appendingPathComponent("onboard-flipper-export-\(UUID().uuidString)")
        try fm.createDirectory(at: exportDir, withIntermediateDirectories: true)

        let csv = generateCSV(from: captures)
        let csvURL = exportDir.appendingPathComponent("labels.csv")
        try csv.write(to: csvURL, atomically: true, encoding: .utf8)

        for capture in captures {
            let src = docsURL.appendingPathComponent(capture.photoFilename)
            let dst = exportDir.appendingPathComponent(capture.photoFilename)
            if fm.fileExists(atPath: src.path) {
                try fm.copyItem(at: src, to: dst)
            }
        }

        AppLogger.export.info("Exported \(captures.count) captures to \(exportDir.lastPathComponent)")
        return exportDir
    }
}
