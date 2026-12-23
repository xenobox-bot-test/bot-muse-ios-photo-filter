import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalHarmonicMeanLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalHarmonicMeanText() {
        XCTAssertEqual(makeModel().ratioTotalHarmonicMeanText, "비율 총합 조화 평균 43.80")
    }

    func testRatioTotalHarmonicMeanTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalHarmonicMeanText, "비율 총합 조화 평균 32.71")
    }

    func testRatioTotalHarmonicMeanTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalHarmonicMeanText, "비율 총합 조화 평균 43.80")
    }
}
