import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HistoryButtonTitleTests: XCTestCase {
    func testHistoryButtonsShowCounts() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.undoButtonTitle, "실행 취소")
        model.applyPreset(.vivid)
        XCTAssertEqual(model.undoButtonTitle, "실행 취소 1개")
        model.undo()
        XCTAssertEqual(model.redoButtonTitle, "다시 실행 1개")
    }
}
