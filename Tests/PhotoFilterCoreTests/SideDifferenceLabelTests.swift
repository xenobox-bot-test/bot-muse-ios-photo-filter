import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideDifferenceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultSideDifferenceText() {
        XCTAssertEqual(makeModel().sideDifferenceText, "가로세로 차 20")
    }

    func testSideDifferenceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 0")
    }

    func testSideDifferenceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 20")
    }
}
