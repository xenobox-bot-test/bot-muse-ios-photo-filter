import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalGeometricHarmonicGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalGeometricHarmonicGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 5.74")
    }

    func testRatioTotalGeometricHarmonicGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 9.97")
    }

    func testRatioTotalGeometricHarmonicGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 9.97")
        model.redo()
        XCTAssertEqual(model.ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 7.29")
    }
}
