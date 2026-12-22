import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 30, height: 40)))
    }

    func testDefaultDiagonalText() {
        XCTAssertEqual(makeModel().diagonalText, "대각선 50.0")
    }

    func testDiagonalTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalText, "대각선 42.4")
    }

    func testDiagonalTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalText, "대각선 50.0")
    }
}
