import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultPerimeterText() {
        XCTAssertEqual(makeModel().perimeterText, "둘레 120")
    }

    func testPerimeterTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.perimeterText, "둘레 80")
    }

    func testPerimeterTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.perimeterText, "둘레 120")
    }
}
