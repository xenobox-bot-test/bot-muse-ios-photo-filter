import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportBaseNameTests: XCTestCase {
    func testExportBaseNameBoundsAndFallback() throws {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8)))
        XCTAssertEqual(editor.setExportBaseName("  내 사진  "), "내 사진")
        XCTAssertEqual(editor.setExportBaseName("   "), "photo-filter")
        XCTAssertEqual(editor.setExportBaseName(String(repeating: "가", count: 50)).count, 40)
        editor.setExportBaseName("내 사진")
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        XCTAssertTrue(editor.exportToFile(format: .png, directory: directory))
        XCTAssertTrue(try XCTUnwrap(editor.exportedPhoto).url.lastPathComponent.hasPrefix("내-사진-"))
    }
}
