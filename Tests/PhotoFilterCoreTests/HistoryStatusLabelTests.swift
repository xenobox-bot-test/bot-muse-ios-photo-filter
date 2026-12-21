import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HistoryStatusLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultHistoryStatusText() {
        XCTAssertEqual(makeModel().historyStatusText, "편집 기록 없음")
    }

    func testHistoryStatusTextAfterEdit() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.historyStatusText, "되돌리기 가능")
    }

    func testHistoryStatusTextAfterUndo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.historyStatusText, "다시 실행 가능")
    }
}
