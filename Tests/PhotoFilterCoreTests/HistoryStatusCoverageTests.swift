import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HistoryStatusCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testHistoryStatusTextWithUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.historyStatusText, "되돌리기와 다시 실행 가능")
    }

    func testHistoryStatusTextAfterRedoToLatest() {
        let model = makeModel()
        model.rotate()
        model.undo()
        model.redo()
        XCTAssertEqual(model.historyStatusText, "되돌리기 가능")
    }

    func testHistoryStatusTextAfterNewEditClearsRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        model.cropToCenterSquare()
        XCTAssertEqual(model.historyStatusText, "되돌리기 가능")
    }
}
