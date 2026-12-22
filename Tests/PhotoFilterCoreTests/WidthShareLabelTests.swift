import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class WidthShareLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultWidthShareText() {
        XCTAssertEqual(makeModel().widthShareText, "가로 비중 66.7%")
    }

    func testWidthShareTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.widthShareText, "가로 비중 50.0%")
    }

    func testWidthShareTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.widthShareText, "가로 비중 33.3%")
    }
}
