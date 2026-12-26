import CoreImage
import XCTest
@testable import PhotoFilterCore
@MainActor final class ExportNameColonTests: XCTestCase {
    func testColon() {
        let model = PhotoEditorModel(original: CIImage(color: .black).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 10)))
        XCTAssertEqual(model.setExportBaseName("a:b"), "a-b")
    }
}
