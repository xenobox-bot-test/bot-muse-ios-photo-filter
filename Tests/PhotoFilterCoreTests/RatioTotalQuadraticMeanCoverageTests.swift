import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticMeanCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalQuadraticMeanTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalQuadraticMeanText, "비율 총합 이차 평균 45.51")
    }

    func testRatioTotalQuadraticMeanTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalQuadraticMeanText, "비율 총합 이차 평균 76.32")
    }

    func testRatioTotalQuadraticMeanTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalQuadraticMeanText, "비율 총합 이차 평균 76.32")
        model.redo()
        XCTAssertEqual(model.ratioTotalQuadraticMeanText, "비율 총합 이차 평균 56.44")
    }
}
