import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultSideRatioText() {
        XCTAssertEqual(makeModel().sideRatioText, "긴 변 대 짧은 변 2.00:1")
    }

    func testSideRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.sideRatioText, "긴 변 대 짧은 변 1.00:1")
    }

    func testSideRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.sideRatioText, "긴 변 대 짧은 변 2.00:1")
    }
}
