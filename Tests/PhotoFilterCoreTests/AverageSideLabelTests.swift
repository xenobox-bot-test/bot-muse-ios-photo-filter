import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AverageSideLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAverageSideText() {
        XCTAssertEqual(makeModel().averageSideText, "평균 변 30.0")
    }

    func testAverageSideTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.averageSideText, "평균 변 20.0")
    }

    func testAverageSideTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.averageSideText, "평균 변 30.0")
    }
}
