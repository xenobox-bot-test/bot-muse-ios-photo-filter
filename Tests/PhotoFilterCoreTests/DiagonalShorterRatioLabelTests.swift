import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalShorterRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalShorterRatioText() {
        XCTAssertEqual(makeModel().diagonalShorterRatioText, "대각선 대 짧은 변 2.24:1")
    }

    func testDiagonalShorterRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalShorterRatioText, "대각선 대 짧은 변 1.41:1")
    }

    func testDiagonalShorterRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalShorterRatioText, "대각선 대 짧은 변 2.24:1")
    }
}
