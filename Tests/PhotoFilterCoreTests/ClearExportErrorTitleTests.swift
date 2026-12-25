import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearExportErrorTitleTests: XCTestCase {
    func testClearErrorButtonTitleWithoutError() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.clearExportErrorButtonTitle, "내보내기 오류 지우기")
    }
}
