import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReciprocalSideRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultReciprocalSideRatioText() {
        XCTAssertEqual(makeModel().reciprocalSideRatioText, "짧은 변 대 긴 변 0.50:1")
    }

    func testReciprocalSideRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.reciprocalSideRatioText, "짧은 변 대 긴 변 1.00:1")
    }

    func testReciprocalSideRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.reciprocalSideRatioText, "짧은 변 대 긴 변 0.50:1")
    }
}
