import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HistoryRotateTitleTests: XCTestCase {
    func testHistoryTitlesTrackRotateAndUndo() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.rotate()
        model.rotate()
        XCTAssertEqual(model.undoButtonTitle, "실행 취소 2개")
        XCTAssertEqual(model.rotateRightButtonTitle, "오른쪽 회전 180°")
        model.undo()
        XCTAssertEqual(model.redoButtonTitle, "다시 실행 1개")
        XCTAssertEqual(model.rotateRightButtonTitle, "오른쪽 회전 90°")
    }
}
