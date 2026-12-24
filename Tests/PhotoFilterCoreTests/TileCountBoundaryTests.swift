import CoreGraphics
import XCTest
@testable import PhotoFilterCore

final class TileCountBoundaryTests: XCTestCase {
    func testTinyTilesOnHugeExtentStayWithinTileBudget() {
        let policy = ImageMemoryPolicy(tileDimension: 1)
        let rects = policy.tileRects(for: CGRect(x: 0, y: 0, width: 100_000, height: 100_000))
        XCTAssertLessThanOrEqual(rects.count, 4096)
        XCTAssertEqual(rects.first?.width, 1563)
        XCTAssertEqual(rects.last?.maxX, 100_000)
        XCTAssertEqual(rects.last?.maxY, 100_000)
    }

    func testNormalTilesKeepRequestedDimension() {
        let policy = ImageMemoryPolicy(tileDimension: 1024)
        let rects = policy.tileRects(for: CGRect(x: 0, y: 0, width: 2048, height: 1024))
        XCTAssertEqual(rects.count, 2)
        XCTAssertEqual(rects[0].width, 1024)
    }

    func testInfiniteExtentProducesNoTiles() {
        let policy = ImageMemoryPolicy(tileDimension: 1024)
        XCTAssertTrue(policy.tileRects(for: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 100)).isEmpty)
    }
}
