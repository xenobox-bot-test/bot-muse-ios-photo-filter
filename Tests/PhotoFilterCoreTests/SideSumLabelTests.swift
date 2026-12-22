import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultSideSumText() {
        XCTAssertEqual(makeModel().sideSumText, "가로세로 합 60")
    }

    func testSideSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.sideSumText, "가로세로 합 40")
    }

    func testSideSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.sideSumText, "가로세로 합 60")
    }
}
