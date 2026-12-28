import XCTest
@testable import SevenZipKit

private final class Recorder: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [UInt64] = []
    private var stop = false
    func add(_ v: UInt64) { lock.lock(); values.append(v); lock.unlock() }
    var all: [UInt64] { lock.lock(); defer { lock.unlock() }; return values }
    func cancel() { lock.lock(); stop = true; lock.unlock() }
    var cancelled: Bool { lock.lock(); defer { lock.unlock() }; return stop }
}

final class ResilientCopyProgressTests: XCTestCase {
    private func makeFile(megabytes: Int) throws -> (dir: URL, file: URL) {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("7zk-rcp-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("big.bin")
        try Data(repeating: 7, count: megabytes << 20).write(to: file)
        return (dir, file)
    }

    func testProgressCountsBytesAndEndsAtSize() throws {
        let (dir, file) = try makeFile(megabytes: 24)
        defer { try? FileManager.default.removeItem(at: dir) }
        let recorder = Recorder()
        let destination = dir.appendingPathComponent("copy.bin")
        try ResilientCopy.copyItem(at: file, to: destination, progress: { recorder.add($0) }, shouldCancel: nil)
        let values = recorder.all
        XCTAssertFalse(values.isEmpty)
        XCTAssertEqual(values, values.sorted())
        XCTAssertEqual(values.last, 24 << 20)
        XCTAssertEqual(try Data(contentsOf: destination), try Data(contentsOf: file))
    }

    func testCancelRemovesPartialFile() throws {
        let (dir, file) = try makeFile(megabytes: 64)
        defer { try? FileManager.default.removeItem(at: dir) }
        let recorder = Recorder()
        let destination = dir.appendingPathComponent("copy.bin")
        XCTAssertThrowsError(try ResilientCopy.copyItem(
            at: file, to: destination,
            progress: { recorder.add($0); recorder.cancel() },
            shouldCancel: { recorder.cancelled }
        )) { XCTAssertTrue($0 is CancellationError) }
        XCTAssertFalse(FileManager.default.fileExists(atPath: destination.path))
        XCTAssertLessThan(recorder.all.last ?? 0, 64 << 20)
    }
}
