import CoreGraphics
import XCTest
@testable import PhotoFilterCore

final class TileOriginBoundaryTests: XCTestCase {
    func testNegativeSizeExtentIsStandardized() {
        let rects = ImageMemoryPolicy(tileDimension: 10).tileRects(for: CGRect(x: 20, y: 10, width: -20, height: -10))
        XCTAssertEqual(rects.first, CGRect(x: 0, y: 0, width: 10, height: 10))
        XCTAssertEqual(rects.count, 2)
    }

    func testNonFiniteOriginReturnsNoTiles() {
        XCTAssertTrue(ImageMemoryPolicy().tileRects(for: CGRect(x: CGFloat.nan, y: 0, width: 10, height: 10)).isEmpty)
        XCTAssertTrue(ImageMemoryPolicy().tileRects(for: CGRect(x: 0, y: CGFloat.infinity, width: 10, height: 10)).isEmpty)
    }

    func testOffsetExtentKeepsOrigin() {
        let rects = ImageMemoryPolicy(tileDimension: 10).tileRects(for: CGRect(x: 5, y: 7, width: 10, height: 10))
        XCTAssertEqual(rects, [CGRect(x: 5, y: 7, width: 10, height: 10)])
    }
}
