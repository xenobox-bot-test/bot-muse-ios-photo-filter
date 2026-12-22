import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareDifferenceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultShareDifferenceText() {
        XCTAssertEqual(makeModel().shareDifferenceText, "비중 차 33.3%")
    }

    func testShareDifferenceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.shareDifferenceText, "비중 차 0.0%")
    }

    func testShareDifferenceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.shareDifferenceText, "비중 차 33.3%")
    }
}
