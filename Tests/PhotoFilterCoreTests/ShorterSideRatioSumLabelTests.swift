import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSideRatioSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultShorterSideRatioSumText() {
        XCTAssertEqual(makeModel().shorterSideRatioSumText, "짧은 변 비율 합 1.11")
    }

    func testShorterSideRatioSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.shorterSideRatioSumText, "짧은 변 비율 합 1.96")
    }

    func testShorterSideRatioSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.shorterSideRatioSumText, "짧은 변 비율 합 1.11")
    }
}
