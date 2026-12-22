import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testSideSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.sideSumText, "가로세로 합 30")
    }

    func testSideSumTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.undo()
        XCTAssertEqual(model.sideSumText, "가로세로 합 60")
        model.redo()
        XCTAssertEqual(model.sideSumText, "가로세로 합 30")
    }

    func testSideSumTextResets() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.reset()
        XCTAssertEqual(model.sideSumText, "가로세로 합 60")
    }
}
