import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSideRatioAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultShorterSideRatioAverageText() {
        XCTAssertEqual(makeModel().shorterSideRatioAverageText, "짧은 변 비율 평균 0.37")
    }

    func testShorterSideRatioAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.shorterSideRatioAverageText, "짧은 변 비율 평균 0.65")
    }

    func testShorterSideRatioAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.shorterSideRatioAverageText, "짧은 변 비율 평균 0.37")
    }
}
