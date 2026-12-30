import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoStoryDraftTests: XCTestCase {
    func testStoryOrderPublishAndPersistence() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("stories.json")
        let model = PhotoStoryModel(store: PhotoStoryStore(fileURL: url))
        let first = PhotoItem(title: "첫 장면", album: "여행")
        let second = PhotoItem(title: "둘째 장면", album: "여행")
        let library = PhotoLibrary(photos: [first, second])
        XCTAssertTrue(model.add(title: "  여름 여행  ", introduction: "바다에서"))
        let draftID = model.drafts[0].id
        XCTAssertFalse(model.setPublished(draftID, published: true, in: library))
        XCTAssertTrue(model.appendPhoto(first.id, to: draftID))
        XCTAssertTrue(model.appendPhoto(second.id, to: draftID))
        XCTAssertFalse(model.appendPhoto(first.id, to: draftID))
        XCTAssertTrue(model.movePhoto(in: draftID, from: 1, to: 0))
        XCTAssertEqual(model.drafts[0].photos(in: library).map(\.title), ["둘째 장면", "첫 장면"])
        XCTAssertTrue(model.setPublished(draftID, published: true, in: library))
        let reloaded = PhotoStoryModel(store: PhotoStoryStore(fileURL: url))
        XCTAssertTrue(reloaded.drafts[0].isPublished)
        XCTAssertEqual(reloaded.drafts[0].title, "여름 여행")
    }

    func testMissingPhotoBlocksPublish() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("stories.json")
        let model = PhotoStoryModel(store: PhotoStoryStore(fileURL: url))
        XCTAssertTrue(model.add(title: "빈 이야기"))
        XCTAssertTrue(model.appendPhoto(UUID(), to: model.drafts[0].id))
        XCTAssertFalse(model.setPublished(model.drafts[0].id, published: true, in: PhotoLibrary()))
        XCTAssertNotNil(model.errorMessage)
    }
}
