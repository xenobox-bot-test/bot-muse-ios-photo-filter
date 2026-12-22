import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaPerimeterRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAreaPerimeterRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.areaPerimeterRatioText, "넓이 대 둘레 3.33:1")
    }

    func testAreaPerimeterRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.areaPerimeterRatioText, "넓이 대 둘레 6.67:1")
    }

    func testAreaPerimeterRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.areaPerimeterRatioText, "넓이 대 둘레 6.67:1")
        model.redo()
        XCTAssertEqual(model.areaPerimeterRatioText, "넓이 대 둘레 5.00:1")
    }
}
