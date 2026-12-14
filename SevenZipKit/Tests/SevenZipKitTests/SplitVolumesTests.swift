import XCTest
@testable import SevenZipKit

final class SplitVolumesTests: XCTestCase {
    private func url(_ path: String) -> URL { URL(fileURLWithPath: path) }

    private func folder(_ names: [String]) throws -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("7zk-vol-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for name in names { try Data([1]).write(to: dir.appendingPathComponent(name)) }
        return dir
    }

    func testOnlyArchiveExtensionPlusNumberIsAVolume() {
        XCTAssertEqual(SplitVolumes.volumeNumber(of: url("/x/daphne batocera.7z.001")), 1)
        XCTAssertEqual(SplitVolumes.volumeNumber(of: url("/x/a.zip.017")), 17)
        XCTAssertEqual(SplitVolumes.volumeNumber(of: url("/x/A.7Z.002")), 2)
        XCTAssertNil(SplitVolumes.volumeNumber(of: url("/x/movie.001")))
        XCTAssertNil(SplitVolumes.volumeNumber(of: url("/x/movie.mkv.001")))
        XCTAssertNil(SplitVolumes.volumeNumber(of: url("/x/a.7z")))
        XCTAssertNil(SplitVolumes.volumeNumber(of: url("/x/a.7z.0001")))
        XCTAssertNil(SplitVolumes.volumeNumber(of: url("/x/a.7z.0a1")))
    }

    func testLaterSevenZipVolumeResolvesToFirst() throws {
        let dir = try folder(["set name.7z.001", "set name.7z.002", "set name.7z.003", "lone.7z.002", "video.mkv.001", "video.mkv.002"])
        defer { try? FileManager.default.removeItem(at: dir) }
        let first = dir.appendingPathComponent("set name.7z.001")
        XCTAssertEqual(SplitVolumes.firstVolume(for: dir.appendingPathComponent("set name.7z.003")), first)
        XCTAssertEqual(SplitVolumes.firstVolume(for: first), first)
        let lone = dir.appendingPathComponent("lone.7z.002")
        XCTAssertEqual(SplitVolumes.firstVolume(for: lone), lone)
        let video = dir.appendingPathComponent("video.mkv.002")
        XCTAssertEqual(SplitVolumes.firstVolume(for: video), video)
    }

    func testRarNewStyleKeepsZeroPadding() throws {
        let cases = [
            ("Set.part1.rar", "Set.part3.rar"),
            ("Set.part01.rar", "Set.part12.rar"),
            ("Set X.part001.rar", "Set X.part010.rar"),
        ]
        for (first, later) in cases {
            let dir = try folder([first, later])
            defer { try? FileManager.default.removeItem(at: dir) }
            XCTAssertEqual(SplitVolumes.firstVolume(for: dir.appendingPathComponent(later)).lastPathComponent, first)
            XCTAssertEqual(SplitVolumes.firstVolume(for: dir.appendingPathComponent(first)).lastPathComponent, first)
        }
    }

    func testOldStyleRarAndArj() throws {
        let dir = try folder(["old.rar", "old.r00", "old.r07", "arj.arj", "arj.a01"])
        defer { try? FileManager.default.removeItem(at: dir) }
        XCTAssertEqual(SplitVolumes.firstVolume(for: dir.appendingPathComponent("old.r07")).lastPathComponent, "old.rar")
        XCTAssertEqual(SplitVolumes.firstVolume(for: dir.appendingPathComponent("old.r00")).lastPathComponent, "old.rar")
        XCTAssertEqual(SplitVolumes.firstVolume(for: dir.appendingPathComponent("arj.a01")).lastPathComponent, "arj.arj")
    }

    func testNothingRedirectedWhenFirstVolumeMissing() throws {
        let dir = try folder(["lone.part2.rar", "x.r00", "report.a01", "data.r05", "keep.zip", "keep.z01"])
        defer { try? FileManager.default.removeItem(at: dir) }
        for name in ["lone.part2.rar", "x.r00", "report.a01", "data.r05", "keep.z01", "keep.zip"] {
            let u = dir.appendingPathComponent(name)
            XCTAssertEqual(SplitVolumes.firstVolume(for: u), u, "\(name) stays as it is")
        }
    }
}
