import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HalfPerimeterLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultHalfPerimeterText() {
        XCTAssertEqual(makeModel().halfPerimeterText, "반둘레 60")
    }

    func testHalfPerimeterTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.halfPerimeterText, "반둘레 40")
    }

    func testHalfPerimeterTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.halfPerimeterText, "반둘레 60")
    }
}
