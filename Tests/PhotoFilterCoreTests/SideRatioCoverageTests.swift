import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testSideRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.sideRatioText, "긴 변 대 짧은 변 2.00:1")
    }

    func testSideRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.sideRatioText, "긴 변 대 짧은 변 2.00:1")
        model.redo()
        XCTAssertEqual(model.sideRatioText, "긴 변 대 짧은 변 1.00:1")
    }

    func testSideRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.sideRatioText, "긴 변 대 짧은 변 2.00:1")
    }
}
