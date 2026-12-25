import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LastExportFormatTests: XCTestCase {
    func testSuccessfulExportRemembersFormatAndMarksButton() throws {
        let suite = "LastExportFormatTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)), defaults: defaults)
        XCTAssertNil(model.lastExportFormatName)
        XCTAssertEqual(model.exportButtonTitle(for: "PNG"), "PNG 내보내기 photo-filter")
        XCTAssertTrue(model.exportToFile(format: .png, directory: directory))
        XCTAssertEqual(model.lastExportFormatName, "PNG")
        XCTAssertEqual(model.exportButtonTitle(for: "PNG"), "✓ PNG 내보내기 photo-filter")
        XCTAssertEqual(model.exportButtonTitle(for: "JPEG"), "JPEG 내보내기 photo-filter 90%")
        let restored = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)), defaults: defaults)
        XCTAssertEqual(restored.lastExportFormatName, "PNG")
        try? FileManager.default.removeItem(at: directory)
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedLastExportFormatIsIgnored() {
        let suite = "LastExportFormatTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("GIF", forKey: "export-last-format")
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)), defaults: defaults)
        XCTAssertNil(model.lastExportFormatName)
        defaults.removePersistentDomain(forName: suite)
    }
}
