import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioDifferenceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultPerimeterRatioDifferenceText() {
        XCTAssertEqual(makeModel().perimeterRatioDifferenceText, "둘레 비율 차이 0.17")
    }

    func testPerimeterRatioDifferenceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.perimeterRatioDifferenceText, "둘레 비율 차이 0.00")
    }

    func testPerimeterRatioDifferenceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.perimeterRatioDifferenceText, "둘레 비율 차이 0.17")
    }
}
