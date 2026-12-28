import XCTest
@testable import SevenZipKit

final class RunnerCancelTests: XCTestCase {
    func testStubbornProcessIsKilledAfterCancel() async throws {
        let shell = try SevenZipExecutable(validatingURL: URL(fileURLWithPath: "/bin/sh"))
        let runner = SevenZipRunner(executable: shell)
        let started = Date()
        let task = Task {
            try await runner.stream(["-c", "trap '' TERM; exec sleep 60"]) { _ in }
        }
        try await Task.sleep(nanoseconds: 500_000_000)
        task.cancel()
        _ = try? await task.value
        XCTAssertLessThan(Date().timeIntervalSince(started), 10)
    }
}
