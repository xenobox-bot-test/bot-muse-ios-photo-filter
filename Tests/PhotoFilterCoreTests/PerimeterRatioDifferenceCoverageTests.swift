import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioDifferenceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testPerimeterRatioDifferenceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.perimeterRatioDifferenceText, "둘레 비율 차이 0.17")
    }

    func testPerimeterRatioDifferenceTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.perimeterRatioDifferenceText, "둘레 비율 차이 0.17")
    }

    func testPerimeterRatioDifferenceTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.perimeterRatioDifferenceText, "둘레 비율 차이 0.17")
        model.redo()
        XCTAssertEqual(model.perimeterRatioDifferenceText, "둘레 비율 차이 0.00")
    }
}
