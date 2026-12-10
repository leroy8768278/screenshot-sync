import Foundation

enum OriginalFileCopy {
    static func save(from source: URL, to destination: URL) throws {
        let files = FileManager.default
        let original = source.resolvingSymlinksInPath()
        guard try original.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
            throw CocoaError(.fileReadUnknown, userInfo: [
                NSURLErrorKey: source, NSLocalizedDescriptionKey: "请选择可读取的文件。"
            ])
        }
        if original.standardizedFileURL == destination.resolvingSymlinksInPath().standardizedFileURL {
            return
        }

        // Stage a complete copy on the destination volume before replacing an existing file.
        let temporary = try files.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                      appropriateFor: destination, create: true)
        defer { try? files.removeItem(at: temporary) }
        let staged = temporary.appendingPathComponent("copy")
        try files.copyItem(at: original, to: staged)
        var isDirectory: ObjCBool = false
        if files.fileExists(atPath: destination.path, isDirectory: &isDirectory) {
            guard !isDirectory.boolValue else {
                throw CocoaError(.fileWriteFileExists, userInfo: [NSURLErrorKey: destination])
            }
            _ = try files.replaceItemAt(destination, withItemAt: staged)
        } else {
            try files.moveItem(at: staged, to: destination)
        }
    }
}
