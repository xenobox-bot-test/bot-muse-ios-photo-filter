import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSidePerimeterRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultLongSidePerimeterRatioText() {
        XCTAssertEqual(makeModel().longSidePerimeterRatioText, "긴 변 대 둘레 0.33:1")
    }

    func testLongSidePerimeterRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.longSidePerimeterRatioText, "긴 변 대 둘레 0.25:1")
    }

    func testLongSidePerimeterRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.longSidePerimeterRatioText, "긴 변 대 둘레 0.33:1")
    }
}
