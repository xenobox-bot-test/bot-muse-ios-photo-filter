import XCTest
@testable import PhotoFilterCore

final class HistoryCountBoundaryTests: XCTestCase {
    func testUndoHistoryKeepsOnlyNewestStates() {
        var history = EditHistory(maxHistoryCount: 3)
        for index in 1...5 {
            history.apply(EditState(settings: FilterSettings(exposure: Double(index) / 10)))
        }
        XCTAssertEqual(history.undoCount, 3)
        XCTAssertEqual(history.undo().settings.exposure, 0.4, accuracy: 0.0001)
        XCTAssertEqual(history.undo().settings.exposure, 0.3, accuracy: 0.0001)
        XCTAssertEqual(history.undo().settings.exposure, 0.2, accuracy: 0.0001)
        XCTAssertFalse(history.canUndo)
    }

    func testRedoHistoryKeepsOnlyNewestStates() {
        var history = EditHistory(maxHistoryCount: 2)
        for index in 1...3 {
            history.apply(EditState(settings: FilterSettings(exposure: Double(index) / 10)))
        }
        history.undo()
        history.undo()
        XCTAssertEqual(history.redoCount, 2)
        XCTAssertEqual(history.redo().settings.exposure, 0.2, accuracy: 0.0001)
    }

    func testNonPositiveHistoryLimitFallsBackToOne() {
        var history = EditHistory(maxHistoryCount: 0)
        history.apply(EditState(settings: FilterSettings(exposure: 0.1)))
        history.apply(EditState(settings: FilterSettings(exposure: 0.2)))
        XCTAssertEqual(history.maxHistoryCount, 1)
        XCTAssertEqual(history.undoCount, 1)
    }
}
