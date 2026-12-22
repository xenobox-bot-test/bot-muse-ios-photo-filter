import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSidePerimeterRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testLongSidePerimeterRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.longSidePerimeterRatioText, "긴 변 대 둘레 0.33:1")
    }

    func testLongSidePerimeterRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.longSidePerimeterRatioText, "긴 변 대 둘레 0.33:1")
    }

    func testLongSidePerimeterRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.longSidePerimeterRatioText, "긴 변 대 둘레 0.33:1")
        model.redo()
        XCTAssertEqual(model.longSidePerimeterRatioText, "긴 변 대 둘레 0.25:1")
    }
}
