import Foundation
import UIKit

/// Persists scan photos under Application Support for SwiftData records.
enum PhotoStorageService {
    private static var scansDirectoryURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("ThriftScan/scans", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static func saveJPEGImages(_ images: [UIImage], quality: CGFloat = 0.82) throws -> [String] {
        var names: [String] = []
        for image in images {
            guard let data = image.jpegData(compressionQuality: quality) else { continue }
            let name = UUID().uuidString + ".jpg"
            let url = scansDirectoryURL.appendingPathComponent(name)
            try data.write(to: url, options: [.atomic])
            names.append(name)
        }
        guard names.count == images.count else {
            throw PhotoStorageError.encodingFailed
        }
        return names
    }

    static func loadImage(relativeName: String) -> UIImage? {
        let url = scansDirectoryURL.appendingPathComponent(relativeName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func deleteImages(relativeNames: [String]) {
        for name in relativeNames {
            let url = scansDirectoryURL.appendingPathComponent(name)
            try? FileManager.default.removeItem(at: url)
        }
    }
}

enum PhotoStorageError: Error {
    case encodingFailed
}
