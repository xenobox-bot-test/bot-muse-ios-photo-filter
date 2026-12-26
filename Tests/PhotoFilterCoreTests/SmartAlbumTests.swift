import XCTest
@testable import PhotoFilterCore

@MainActor
final class SmartAlbumTests: XCTestCase {
    private func makeStore() -> SmartAlbumStore {
        SmartAlbumStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("smart-albums.json"))
    }

    private var library: PhotoLibrary {
        PhotoLibrary(photos: [
            PhotoItem(title: "제주 바다", album: "여행", tags: ["바다", "여름"]),
            PhotoItem(title: "서울 야경", album: "도시", tags: ["밤"]),
            PhotoItem(title: "바다 산책", album: "일상", tags: ["바다"])
        ])
    }

    func testAllAndAnyMatching() {
        let all = SmartAlbumRule(name: "여행 바다", album: "여행", tag: "#바다", matchMode: .all)
        XCTAssertEqual(all.photos(in: library).map(\.title), ["제주 바다"])
        let any = SmartAlbumRule(name: "바다나 밤", tag: "바다", query: "야경", matchMode: .any)
        XCTAssertEqual(any.photos(in: library).count, 3)
        let queryOnly = SmartAlbumRule(name: "제주", query: "제주")
        XCTAssertEqual(queryOnly.photos(in: library).map(\.title), ["제주 바다"])
        XCTAssertFalse(SmartAlbumRule(name: "빈 조건").matches(library.photos[0]))
    }

    func testAddValidationDuplicateAndLimit() {
        let model = SmartAlbumModel(store: makeStore(), maxRuleCount: 1)
        XCTAssertFalse(model.add(name: " ", tag: "바다"))
        XCTAssertFalse(model.add(name: "조건 없음"))
        XCTAssertTrue(model.add(name: " 바다 모음 ", tag: "#바다"))
        XCTAssertEqual(model.rules.first?.name, "바다 모음")
        XCTAssertEqual(model.rules.first?.tag, "바다")
        XCTAssertFalse(model.add(name: "다른 앨범", tag: "밤"))
        XCTAssertEqual(model.rules.count, 1)
    }

    func testDuplicateNameRejectedWhenRoomRemains() {
        let model = SmartAlbumModel(store: makeStore())
        XCTAssertTrue(model.add(name: "바다", tag: "바다"))
        XCTAssertFalse(model.add(name: "바다", tag: "밤"))
        XCTAssertNotNil(model.errorMessage)
        XCTAssertEqual(model.rules.count, 1)
    }

    func testPinSortUpdateDeleteAndPersistence() throws {
        let store = makeStore()
        let model = SmartAlbumModel(store: store)
        XCTAssertTrue(model.add(name: "나중", tag: "밤"))
        XCTAssertTrue(model.add(name: "먼저", tag: "바다"))
        let pinned = try XCTUnwrap(model.rules.last)
        XCTAssertTrue(model.togglePinned(pinned.id))
        XCTAssertEqual(model.sortedRules.first?.id, pinned.id)
        XCTAssertEqual(model.pinnedCount, 1)
        XCTAssertTrue(model.update(pinned.id, name: "바다 전체", query: "바다", matchMode: .any))
        XCTAssertEqual(model.rules.first(where: { $0.id == pinned.id })?.name, "바다 전체")
        XCTAssertTrue(model.rules.first(where: { $0.id == pinned.id })?.isPinned == true)
        XCTAssertEqual(model.matchingCount(for: try XCTUnwrap(model.rules.first(where: { $0.id == pinned.id })), in: library), 2)
        let reloaded = SmartAlbumModel(store: store)
        XCTAssertEqual(reloaded.rules.count, 2)
        XCTAssertTrue(reloaded.delete(pinned.id))
        XCTAssertEqual(reloaded.rules.count, 1)
        XCTAssertFalse(reloaded.delete(pinned.id))
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = SmartAlbumModel(store: store)
        XCTAssertTrue(model.rules.isEmpty)
        XCTAssertNotNil(model.errorMessage)
        let json = ##"[{"name":"바다","tag":"#바다"}]"##
        let rules = try JSONDecoder().decode([SmartAlbumRule].self, from: Data(json.utf8))
        XCTAssertEqual(rules.first?.matchMode, .all)
        XCTAssertEqual(rules.first?.isPinned, false)
        XCTAssertEqual(rules.first?.tag, "바다")
    }
}
