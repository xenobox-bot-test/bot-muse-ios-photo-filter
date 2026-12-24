import CoreImage
import XCTest
@testable import PhotoFilterCore

final class ExportMemoryNonFiniteBoundaryTests: XCTestCase {
    func testNaNMemoryDimensionsFallBackToDefaults() {
        let policy = ImageMemoryPolicy(maxPreviewDimension: .nan, tileDimension: .nan)
        XCTAssertEqual(policy.maxPreviewDimension, 2048)
        XCTAssertEqual(policy.tileDimension, 1024)
    }

    func testInfiniteMemoryDimensionsFallBackToDefaults() {
        let policy = ImageMemoryPolicy(maxPreviewDimension: .infinity, tileDimension: -.infinity)
        XCTAssertEqual(policy.maxPreviewDimension, 2048)
        XCTAssertEqual(policy.tileDimension, 1024)
    }

    func testNaNJPEGQualityExportsData() {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8))
        let data = ImageExporter().export(image, state: EditState(settings: .identity), format: .jpeg(quality: .nan))
        XCTAssertNotNil(data)
        XCTAssertFalse(data?.isEmpty ?? true)
    }
}
