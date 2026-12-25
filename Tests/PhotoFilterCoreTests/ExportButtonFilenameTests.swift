import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportButtonFilenameTests: XCTestCase {
    func testExportButtonShowsFileName() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.setExportBaseName("sunset")
        XCTAssertEqual(model.exportButtonTitle(for: "JPEG"), "JPEG 내보내기 sunset 90%")
    }
}
