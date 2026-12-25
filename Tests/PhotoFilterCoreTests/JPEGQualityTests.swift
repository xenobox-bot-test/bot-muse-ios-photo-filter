import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class JPEGQualityTests: XCTestCase {
    func testJPEGQualityClampsAndExports() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8)))
        XCTAssertEqual(editor.jpegQuality, 0.9)
        XCTAssertEqual(editor.setJPEGQuality(2), 1)
        XCTAssertEqual(editor.setJPEGQuality(0), 0.1)
        XCTAssertEqual(editor.setJPEGQuality(.nan), 0.9)
        XCTAssertEqual(editor.jpegQualityPercentText, "90%")
        XCTAssertNotNil(editor.export(format: .jpeg(quality: editor.jpegQuality)))
    }
}
