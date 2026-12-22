import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideDifferenceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testSideDifferenceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 10")
    }

    func testSideDifferenceTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.undo()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 20")
        model.redo()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 10")
    }

    func testSideDifferenceTextResets() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.reset()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 20")
    }
}
