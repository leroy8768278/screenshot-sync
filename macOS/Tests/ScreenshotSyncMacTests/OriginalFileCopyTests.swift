import Foundation
import XCTest
@testable import ScreenshotSyncMac

final class OriginalFileCopyTests: XCTestCase {
    private let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

    override func setUpWithError() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: folder)
    }

    func testCreateAndReplaceKeepExactOriginalBytes() throws {
        let source = folder.appendingPathComponent("原图.png")
        let destination = folder.appendingPathComponent("验收副本.png")
        let second = folder.appendingPathComponent("第二张.png")
        let firstBytes = Data([0, 18, 0xFF, 0xA7])
        let secondBytes = Data([0xFF, 0xA7, 0, 0])
        try firstBytes.write(to: source)
        try secondBytes.write(to: second)

        try OriginalFileCopy.save(from: source, to: destination)
        XCTAssertEqual(try Data(contentsOf: destination), firstBytes)
        try OriginalFileCopy.save(from: second, to: destination)
        XCTAssertEqual(try Data(contentsOf: destination), secondBytes)
        XCTAssertEqual(try Data(contentsOf: source), firstBytes)
        XCTAssertEqual(try Data(contentsOf: second), secondBytes)
    }

    func testMissingSourcePreservesExistingDestination() throws {
        let destination = folder.appendingPathComponent("existing.png")
        let original = Data("keep".utf8)
        try original.write(to: destination)
        XCTAssertThrowsError(try OriginalFileCopy.save(from: folder.appendingPathComponent("missing.png"),
                                                      to: destination))
        XCTAssertEqual(try Data(contentsOf: destination), original)
    }

    func testLinkedSourceExportsIndependentFileAndCanTargetItself() throws {
        let source = folder.appendingPathComponent("source.png")
        let link = folder.appendingPathComponent("linked.png")
        let destination = folder.appendingPathComponent("saved.png")
        let original = Data("original".utf8)
        try original.write(to: source)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: source)
        try OriginalFileCopy.save(from: source, to: source)
        try OriginalFileCopy.save(from: link, to: source)
        XCTAssertEqual(try Data(contentsOf: source), original)
        try OriginalFileCopy.save(from: link, to: destination)
        try FileManager.default.removeItem(at: source)
        XCTAssertEqual(try Data(contentsOf: destination), original)
    }
}
