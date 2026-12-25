import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportButtonsTests: XCTestCase {
    func testExportButtonsProduceData() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertNotNil(editor.export(format: .png))
        XCTAssertNotNil(editor.export(format: .jpeg(quality: model.jpegQuality)))
    }
}
