import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanGeometricHarmonicGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanGeometricHarmonicGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 1.18")
    }

    func testRatioTotalMeanGeometricHarmonicGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 2.16")
    }

    func testRatioTotalMeanGeometricHarmonicGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 2.16")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 1.55")
    }
}
