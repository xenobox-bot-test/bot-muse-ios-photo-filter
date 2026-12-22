import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaPerimeterRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAreaPerimeterRatioText() {
        XCTAssertEqual(makeModel().areaPerimeterRatioText, "넓이 대 둘레 6.67:1")
    }

    func testAreaPerimeterRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.areaPerimeterRatioText, "넓이 대 둘레 5.00:1")
    }

    func testAreaPerimeterRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.areaPerimeterRatioText, "넓이 대 둘레 6.67:1")
    }
}
