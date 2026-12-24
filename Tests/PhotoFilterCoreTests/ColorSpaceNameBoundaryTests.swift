import CoreGraphics
import XCTest
@testable import PhotoFilterCore

final class ColorSpaceNameBoundaryTests: XCTestCase {
    func testMissingColorSpaceIsUnknown() {
        XCTAssertEqual(ImageMetadata.colorSpaceName(nil), "unknown")
        XCTAssertEqual(ImageMetadata.colorSpaceDisplayName(nil), "알 수 없음")
    }

    func testSRGBDisplayName() {
        XCTAssertEqual(ImageMetadata.colorSpaceDisplayName(CGColorSpace(name: CGColorSpace.sRGB)), "sRGB")
    }

    func testDisplayP3DisplayName() {
        XCTAssertEqual(ImageMetadata.colorSpaceDisplayName(CGColorSpace(name: CGColorSpace.displayP3)), "Display P3")
    }
}
