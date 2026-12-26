import CoreImage
import Foundation
import PhotosUI
import SwiftUI

@MainActor
public final class PhotoSelectionModel: ObservableObject {
    @Published public private(set) var editor: PhotoEditorModel?
    @Published public private(set) var errorMessage: String?

    public let maxDataBytes: Int
    public var hasEditor: Bool { editor != nil }
    public var hasError: Bool { errorMessage != nil }
    public var hasEdits: Bool { editor?.hasEdits ?? false }
    public var clearButtonTitle: String {
        guard let editor, editor.hasEdits else { return "사진 지우기" }
        return "사진 지우기 \(editor.currentPresetText)"
    }
    public var clearAccessibilityText: String { hasEdits ? "사진 지우기, 편집 내용이 함께 사라집니다" : "사진 지우기" }
    public var pickerButtonTitle: String {
        guard let editor, editor.hasEdits else { return "사진 선택" }
        return "사진 선택 \(editor.currentPresetText)"
    }
    public var pickerAccessibilityText: String { hasEditor ? "사진 선택, 지금 사진이 선택돼 있어요" : "사진 선택, 아직 사진이 없어요" }

    public init(maxDataBytes: Int = 50_000_000) {
        self.maxDataBytes = min(max(1, maxDataBytes), 50_000_000)
    }

    @discardableResult
    public func load(data: Data) -> Bool {
        guard !data.isEmpty, data.count <= maxDataBytes, let image = CIImage(data: data) else {
            errorMessage = "이미지를 읽을 수 없어요"
            return false
        }
        editor = PhotoEditorModel(original: ImageMemoryPolicy().previewImage(image), defaults: .standard)
        errorMessage = nil
        return true
    }

    @discardableResult
    public func clear() -> Bool {
        guard editor != nil || errorMessage != nil else { return false }
        editor = nil
        errorMessage = nil
        return true
    }
}

@MainActor
public final class PresetIntensityModel: ObservableObject {
    public static let quickPresetValues: [Double] = [0, 0.25, 0.5, 0.75, 1]
    @Published public private(set) var intensity: Double
    private let defaults: UserDefaults?
    private let storageKey: String

    public init(intensity: Double? = nil, defaults: UserDefaults? = nil, storageKey: String = "preset-intensity") {
        self.defaults = defaults
        self.storageKey = storageKey
        let stored = defaults?.object(forKey: storageKey) as? Double
        self.intensity = Self.clamped(intensity ?? stored ?? 1)
    }

    private func save() {
        defaults?.set(intensity, forKey: storageKey)
    }

    @discardableResult
    public func setIntensity(_ value: Double) -> Double {
        intensity = Self.clamped(value)
        save()
        return intensity
    }

    @discardableResult
    public func stepIntensity(by amount: Double) -> Double {
        guard amount.isFinite else { return intensity }
        return setIntensity(intensity + amount)
    }

    public var resetButtonTitle: String { intensity == 1 ? "강도 초기화" : "강도 \(percentText) 초기화" }
    public var resetAccessibilityText: String { intensity == 1 ? "강도 초기화, 이미 100%예요" : "강도 초기화, 지금은 \(percentText)예요" }
    @discardableResult
    public func reset() -> Bool {
        guard intensity != 1 else { return false }
        intensity = 1
        save()
        return true
    }

    public func isQuickPresetSelected(_ value: Double) -> Bool { intensity == Self.clamped(value) }
    public func quickPresetButtonTitle(for value: Double) -> String { isQuickPresetSelected(value) ? "✓ \(Int((Self.clamped(value) * 100).rounded()))%" : "\(Int((Self.clamped(value) * 100).rounded()))%" }
    public func quickPresetAccessibilityText(for value: Double) -> String { intensity == Self.clamped(value) ? "강도 \(Int((Self.clamped(value) * 100).rounded()))%, 지금 선택돼 있어요" : "강도 \(Int((Self.clamped(value) * 100).rounded()))%로 설정" }
    public var accessibilityValueText: String { "강도 \(percentText)" }
    public var percentText: String { "\(Int((intensity * 100).rounded()))%" }

    private static func clamped(_ value: Double) -> Double {
        guard !value.isNaN else { return 0 }
        return min(max(value, 0), 1)
    }
}

@MainActor
public final class FavoritePresetModel: ObservableObject {
    @Published public private(set) var favorites: Set<FilterPreset> = []
    @Published public private(set) var sortsFavoritesFirst: Bool
    @Published public private(set) var showsFavoritesOnly: Bool
    @Published public private(set) var searchText: String
    @Published public private(set) var selectedCategory: FilterCategory?
    @Published public private(set) var sortMode: PresetSortMode
    @Published public private(set) var recentSearchTerms: [String]
    @Published public private(set) var hidesOriginalPreset: Bool
    @Published public private(set) var listDensity: PresetListDensity
    private let defaults: UserDefaults
    private let storageKey: String
    private var sortStorageKey: String { storageKey + "-sorts-favorites-first" }
    private var favoritesOnlyStorageKey: String { storageKey + "-shows-favorites-only" }

    public init(defaults: UserDefaults = .standard, storageKey: String = "favorite-presets") {
        self.defaults = defaults
        self.storageKey = storageKey
        let rawValues = defaults.stringArray(forKey: storageKey) ?? []
        favorites = Set(rawValues.compactMap(FilterPreset.init(rawValue:)))
        sortsFavoritesFirst = defaults.object(forKey: storageKey + "-sorts-favorites-first") as? Bool ?? true
        showsFavoritesOnly = defaults.object(forKey: storageKey + "-shows-favorites-only") as? Bool ?? false
        searchText = String((defaults.string(forKey: storageKey + "-search-text") ?? "").trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        selectedCategory = defaults.string(forKey: storageKey + "-category").flatMap(FilterCategory.init(rawValue:))
        sortMode = defaults.string(forKey: storageKey + "-sort-mode").flatMap(PresetSortMode.init(rawValue:)) ?? .recommended
        var seenTerms: Set<String> = []
        recentSearchTerms = Array((defaults.stringArray(forKey: storageKey + "-recent-search-terms") ?? [])
            .map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }
            .filter { !$0.isEmpty && seenTerms.insert($0.lowercased()).inserted }
            .prefix(5))
        hidesOriginalPreset = defaults.object(forKey: storageKey + "-hides-original-preset") as? Bool ?? false
        listDensity = defaults.string(forKey: storageKey + "-list-density").flatMap(PresetListDensity.init(rawValue:)) ?? .comfortable
    }

    @discardableResult
    public func toggle(_ preset: FilterPreset) -> Bool {
        if favorites.contains(preset) {
            favorites.remove(preset)
            save()
            if favorites.isEmpty && showsFavoritesOnly {
                showsFavoritesOnly = false
                defaults.set(false, forKey: favoritesOnlyStorageKey)
            }
            return false
        }
        favorites.insert(preset)
        save()
        return true
    }

    public func isFavorite(_ preset: FilterPreset) -> Bool { favorites.contains(preset) }
    public func accessibilityText(for preset: FilterPreset) -> String { isFavorite(preset) ? "즐겨찾기 필터 \(preset.categoryBadgeText)" : "필터 \(preset.categoryBadgeText)" }
    public func accessibilityText(for preset: FilterPreset, isCurrent: Bool) -> String { isCurrent ? "\(accessibilityText(for: preset)), 지금 선택돼 있어요" : accessibilityText(for: preset) }
    public func favoriteToggleAccessibilityText(for preset: FilterPreset) -> String { isFavorite(preset) ? "\(preset.displayName) 즐겨찾기 해제" : "\(preset.displayName) 즐겨찾기 추가" }
    public func favoriteToggleTitle(for preset: FilterPreset) -> String { isFavorite(preset) ? "★ 즐겨찾기 해제" : "☆ 즐겨찾기" }

    public var clearAllButtonTitle: String { favorites.isEmpty ? "즐겨찾기 모두 지우기" : "즐겨찾기 \(favorites.count)개 모두 지우기" }
    public var clearAllAccessibilityText: String { favorites.isEmpty ? "즐겨찾기 모두 지우기, 지울 항목이 없어요" : "즐겨찾기 모두 지우기, \(favorites.count)개" }
    @discardableResult
    public func clearAll() -> Int {
        let count = favorites.count
        guard count > 0 else { return 0 }
        favorites = []
        defaults.removeObject(forKey: storageKey)
        if showsFavoritesOnly {
            showsFavoritesOnly = false
            defaults.set(false, forKey: favoritesOnlyStorageKey)
        }
        return count
    }

    private func save() {
        defaults.set(FilterPreset.allCases.filter { favorites.contains($0) }.map(\.rawValue), forKey: storageKey)
    }

    public var favoritesOnlyButtonTitle: String { favorites.isEmpty ? "즐겨찾기만 보기" : (showsFavoritesOnly ? "✓ 즐겨찾기만 보기 \(favorites.count)개" : "즐겨찾기만 보기 \(favorites.count)개") }
    public var favoritesOnlyAccessibilityText: String {
        if showsFavoritesOnly && favorites.isEmpty { return "전체 필터 보기, 지금은 즐겨찾기가 없어요" }
        return showsFavoritesOnly ? "전체 필터 보기, 지금은 즐겨찾기만 보여요" : "즐겨찾기만 보기, 지금은 전체 필터를 보여요"
    }
    @discardableResult
    public func toggleFavoritesOnly() -> Bool {
        showsFavoritesOnly.toggle()
        defaults.set(showsFavoritesOnly, forKey: favoritesOnlyStorageKey)
        return showsFavoritesOnly
    }

    public var emptyCategoryMessage: String {
        selectedCategory != nil && visiblePresets.isEmpty && emptyFavoritesMessage.isEmpty && emptySearchMessage.isEmpty ? "이 카테고리에 보이는 필터가 없어요" : ""
    }
    public var emptyFavoritesMessage: String {
        showsFavoritesOnly && favorites.isEmpty ? "즐겨찾기한 필터가 없어요" : ""
    }

    @discardableResult
    public func setCategory(_ category: FilterCategory?) -> FilterCategory? {
        selectedCategory = category
        if let category { defaults.set(category.rawValue, forKey: storageKey + "-category") } else { defaults.removeObject(forKey: storageKey + "-category") }
        return selectedCategory
    }
    @discardableResult
    public func clearFilters() -> Bool {
        let had = selectedCategory != nil || !searchText.isEmpty || showsFavoritesOnly || hidesOriginalPreset
        setCategory(nil); clearSearch()
        if showsFavoritesOnly { toggleFavoritesOnly() }
        if hidesOriginalPreset { toggleHidesOriginalPreset() }
        return had
    }
    public var clearFiltersButtonTitle: String { "필터 조건 모두 지우기" }
    public func favoriteCount(in category: FilterCategory) -> Int { favorites.filter { $0.category == category }.count }
    public var categoryPickerAccessibilityText: String { selectedCategory.map { "필터 카테고리, \($0.displayName) 선택됨" } ?? "필터 카테고리, 전체 선택됨" }
    @discardableResult
    public func cycleCategory() -> FilterCategory? {
        let all: [FilterCategory?] = [nil] + FilterCategory.allCases.map { Optional($0) }
        let index = all.firstIndex(of: selectedCategory) ?? 0
        return setCategory(all[(index + 1) % all.count])
    }
    @discardableResult
    public func cycleCategoryBackward() -> FilterCategory? {
        let all: [FilterCategory?] = [nil] + FilterCategory.allCases.map { Optional($0) }
        let index = all.firstIndex(of: selectedCategory) ?? 0
        return setCategory(all[(index + all.count - 1) % all.count])
    }
    public var categorySummaryText: String { selectedCategory.map { "\($0.displayName) 필터 \(visiblePresets.count)개" } ?? "전체 필터 \(visiblePresets.count)개" }
    public func categoryButtonTitle(for category: FilterCategory?) -> String { selectedCategory == category ? "✓ \(category?.displayName ?? "전체")" : (category?.displayName ?? "전체") }
    @discardableResult
    public func setSearchText(_ value: String) -> String {
        searchText = String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        defaults.set(searchText, forKey: storageKey + "-search-text")
        return searchText
    }

    @discardableResult
    public func clearSearch() -> Bool {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { searchText = ""; defaults.set("", forKey: storageKey + "-search-text"); return false }
        searchText = ""
        defaults.set("", forKey: storageKey + "-search-text")
        return true
    }
    public var clearSearchButtonTitle: String {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty ? "검색 지우기" : "'\(query)' 검색 지우기"
    }
    public var searchAccessibilityText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "필터 검색, 입력 없음" : "필터 검색, \(searchText.trimmingCharacters(in: .whitespacesAndNewlines))"
    }

    @discardableResult
    public func recordCurrentSearchTerm() -> [String] {
        let term = String(searchText.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !term.isEmpty else { return recentSearchTerms }
        recentSearchTerms = Array(([term] + recentSearchTerms.filter { $0.lowercased() != term.lowercased() }).prefix(5))
        defaults.set(recentSearchTerms, forKey: storageKey + "-recent-search-terms")
        return recentSearchTerms
    }
    @discardableResult
    public func clearRecentSearchTerms() -> Int {
        let count = recentSearchTerms.count
        guard count > 0 else { return 0 }
        recentSearchTerms = []
        defaults.removeObject(forKey: storageKey + "-recent-search-terms")
        return count
    }
    public var clearRecentSearchTermsButtonTitle: String { recentSearchTerms.isEmpty ? "최근 검색어 지우기" : "최근 검색어 \(recentSearchTerms.count)개 지우기" }
    public func recentSearchTermButtonTitle(_ term: String) -> String { searchText.lowercased() == term.lowercased() ? "✓ \(term)" : term }
    public func recentSearchTermAccessibilityText(_ term: String) -> String { searchText.lowercased() == term.lowercased() ? "최근 검색어 \(term), 지금 검색 중이에요" : "최근 검색어 \(term)으로 검색" }

    public var resultCountText: String { "필터 \(visiblePresets.count)개" }
    public var emptySearchMessage: String {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && visiblePresets.isEmpty && emptyFavoritesMessage.isEmpty ? "검색 결과가 없어요" : ""
    }

    @discardableResult
    public func toggleHidesOriginalPreset() -> Bool {
        hidesOriginalPreset.toggle()
        defaults.set(hidesOriginalPreset, forKey: storageKey + "-hides-original-preset")
        return hidesOriginalPreset
    }
    public var hidesOriginalPresetButtonTitle: String { hidesOriginalPreset ? "✓ 원본 숨김" : "원본 숨기기" }
    public var hidesOriginalPresetAccessibilityText: String { hidesOriginalPreset ? "원본 필터 보이기, 지금은 원본을 숨기고 있어요" : "원본 필터 숨기기, 지금은 원본도 보여요" }

    public var visiblePresets: [FilterPreset] {
        let categoryBase = selectedCategory.map { category in orderedPresets.filter { $0.category == category } } ?? orderedPresets
        let favoriteBase = showsFavoritesOnly ? categoryBase.filter { favorites.contains($0) } : categoryBase
        let base = hidesOriginalPreset ? favoriteBase.filter { $0 != .original } : favoriteBase
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return sortedByName(base) }
        return sortedByName(base.filter { $0.displayName.localizedCaseInsensitiveContains(query) || $0.rawValue.localizedCaseInsensitiveContains(query) || $0.category.displayName.localizedCaseInsensitiveContains(query) || $0.category.rawValue.localizedCaseInsensitiveContains(query) })
    }

    private func sortedByName(_ presets: [FilterPreset]) -> [FilterPreset] {
        guard sortMode != .recommended else { return presets }
        let ascending = presets.sorted {
            let order = $0.displayName.localizedCompare($1.displayName)
            if order != .orderedSame { return order == .orderedAscending }
            return $0.rawValue < $1.rawValue
        }
        let sorted = sortMode == .nameAscending ? ascending : Array(ascending.reversed())
        guard sortsFavoritesFirst else { return sorted }
        return sorted.filter { favorites.contains($0) } + sorted.filter { !favorites.contains($0) }
    }

    @discardableResult
    public func cycleSortMode() -> PresetSortMode {
        sortMode = sortMode.next
        defaults.set(sortMode.rawValue, forKey: storageKey + "-sort-mode")
        return sortMode
    }
    public var sortModeButtonTitle: String { "정렬 \(sortMode.displayName)" }
    public var sortModeAccessibilityText: String { "필터 정렬, 지금은 \(sortMode.displayName)예요. 누르면 \(sortMode.next.displayName)으로 바꿔요" }

    @discardableResult
    public func cycleListDensity() -> PresetListDensity {
        listDensity = listDensity.next
        defaults.set(listDensity.rawValue, forKey: storageKey + "-list-density")
        return listDensity
    }
    public var listDensityButtonTitle: String { "목록 \(listDensity.displayName)" }
    public var listDensityAccessibilityText: String { "필터 목록 밀도, 지금은 \(listDensity.displayName)예요. 누르면 \(listDensity.next.displayName)으로 바꿔요" }

    public func randomPreset<G: RandomNumberGenerator>(excluding current: FilterPreset?, using generator: inout G) -> FilterPreset? {
        visiblePresets.filter { $0 != current }.randomElement(using: &generator)
    }
    public func randomButtonTitle(excluding current: FilterPreset?) -> String {
        let count = visiblePresets.filter { $0 != current }.count
        return count == 0 ? "무작위 필터" : "무작위 필터 \(count)개 중"
    }
    public func randomAccessibilityText(excluding current: FilterPreset?) -> String {
        let count = visiblePresets.filter { $0 != current }.count
        return count == 0 ? "무작위 필터, 고를 필터가 없어요" : "무작위 필터, \(count)개 중에서 골라요"
    }

    @discardableResult
    public func toggleSortsFavoritesFirst() -> Bool {
        sortsFavoritesFirst.toggle()
        defaults.set(sortsFavoritesFirst, forKey: sortStorageKey)
        return sortsFavoritesFirst
    }
    public var sortFavoritesFirstTitle: String { sortsFavoritesFirst ? (favorites.isEmpty ? "✓ 즐겨찾기 먼저" : "✓ 즐겨찾기 \(favorites.count)개 먼저") : "기본 순서" }
    public var sortFavoritesFirstAccessibilityText: String { sortsFavoritesFirst ? "필터 정렬, 지금은 즐겨찾기가 먼저예요" : "필터 정렬, 지금은 기본 순서예요" }
    public var orderedPresets: [FilterPreset] {
        guard sortsFavoritesFirst else { return FilterPreset.allCases }
        return FilterPreset.allCases.filter { favorites.contains($0) } + FilterPreset.allCases.filter { !favorites.contains($0) }
    }
}

@MainActor
public final class RecentPresetModel: ObservableObject {
    @Published public private(set) var recent: [FilterPreset] = []
    @Published public private(set) var limit: Int
    @Published public private(set) var isVisible: Bool
    public static let limitChoices = [3, 5, 10]
    public static func normalizedLimit(_ value: Int) -> Int {
        let bounded = min(max(value, limitChoices.first ?? 3), limitChoices.last ?? 3)
        return limitChoices.min { (abs($0 - bounded), $0) < (abs($1 - bounded), $1) } ?? 3
    }
    private let defaults: UserDefaults
    private let storageKey: String
    private var limitStorageKey: String { storageKey + "-limit" }
    public func accessibilityText(for preset: FilterPreset) -> String { accessibilityText(for: preset, isCurrent: false) }
    public func accessibilityText(for preset: FilterPreset, isCurrent: Bool) -> String { isCurrent ? "최근 사용 필터 \(preset.categoryBadgeText), 현재 선택됨" : "최근 사용 필터 \(preset.categoryBadgeText)" }
    public func buttonTitle(for preset: FilterPreset, isCurrent: Bool) -> String { isCurrent ? "✓ \(preset.categoryBadgeText)" : preset.categoryBadgeText }

    public init(defaults: UserDefaults = .standard, storageKey: String = "recent-presets", limit: Int = 3) {
        self.defaults = defaults
        self.storageKey = storageKey
        let storedLimit = defaults.object(forKey: storageKey + "-limit") as? Int
        self.limit = Self.normalizedLimit(storedLimit ?? limit)
        self.isVisible = defaults.object(forKey: storageKey + "-visible") as? Bool ?? true
        var seen: Set<FilterPreset> = []
        recent = Array((defaults.stringArray(forKey: storageKey) ?? []).compactMap(FilterPreset.init(rawValue:)).filter { $0 != .original && seen.insert($0).inserted }.prefix(self.limit))
    }

    public var visibilityButtonTitle: String { recent.isEmpty ? (isVisible ? "최근 사용 숨기기" : "최근 사용 보이기") : (isVisible ? "최근 사용 \(recent.count)개 숨기기" : "최근 사용 \(recent.count)개 보이기") }
    @discardableResult
    public func toggleVisibility() -> Bool {
        isVisible.toggle()
        defaults.set(isVisible, forKey: storageKey + "-visible")
        return isVisible
    }

    @discardableResult
    public func record(_ preset: FilterPreset) -> [FilterPreset] {
        guard preset != .original else { return recent }
        recent = Array(([preset] + recent.filter { $0 != preset }).prefix(limit))
        defaults.set(recent.map(\.rawValue), forKey: storageKey)
        return recent
    }

    @discardableResult
    public func setLimit(_ value: Int) -> Int {
        limit = Self.normalizedLimit(value)
        defaults.set(limit, forKey: limitStorageKey)
        recent = Array(recent.prefix(limit))
        defaults.set(recent.map(\.rawValue), forKey: storageKey)
        return limit
    }
    public func limitAccessibilityText(for value: Int) -> String { limit == value ? "최근 사용 \(value)개까지, 지금 선택돼 있어요" : "최근 사용 \(value)개까지로 설정" }
    public func limitButtonTitle(for value: Int) -> String { limit == value ? "✓ \(value)개" : "\(value)개" }
    public var clearButtonTitle: String { recent.isEmpty ? "최근 기록 지우기" : "최근 기록 \(recent.count)개 지우기" }
    public var clearAccessibilityText: String { recent.isEmpty ? "최근 기록 지우기, 지울 항목이 없어요" : "최근 기록 지우기, \(recent.count)개" }
    @discardableResult
    public func clear() -> Bool {
        guard !recent.isEmpty else { return false }
        recent = []
        defaults.removeObject(forKey: storageKey)
        return true
    }
    @discardableResult
    public func clearRecent(in category: FilterCategory) -> Bool {
        let before = recent.count
        recent.removeAll { $0.category == category }
        guard recent.count != before else { return false }
        defaults.set(recent.map(\.rawValue), forKey: storageKey)
        return true
    }
}

public struct PhotoFilterAppShell: View {
    @StateObject private var selection = PhotoSelectionModel()
    @StateObject private var customPresets = CustomPresetModel.applicationSupport()
    @StateObject private var photoLibrary = PhotoLibraryModel.applicationSupport()
    @State private var pickerItem: PhotosPickerItem?
    @StateObject private var presetIntensity = PresetIntensityModel(defaults: .standard)
    @StateObject private var favoritePresets = FavoritePresetModel()
    @StateObject private var recentPresets = RecentPresetModel()
    public let library: PhotoLibrary

    public init(library: PhotoLibrary = PhotoLibrary()) {
        self.library = library
    }

    public var body: some View {
        NavigationStack {
            VStack {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label(selection.pickerButtonTitle, systemImage: "photo")
                }
                .accessibilityLabel(selection.pickerAccessibilityText)
                .accessibilityHint("사진 보관함에서 편집할 사진을 고릅니다")
                if let errorMessage = selection.errorMessage {
                    ErrorMessageView(message: errorMessage)
                }
                if let editor = selection.editor {
                    Button(selection.clearButtonTitle) { selection.clear() }
                        .accessibilityLabel(selection.clearAccessibilityText)
                        .accessibilityHint("선택한 사진과 현재 편집 화면을 지웁니다")
                    PhotoEditorCanvas(model: editor)
                    Text(editor.currentPresetText)
                        .font(.subheadline)
                        .accessibilityLabel(editor.currentPresetAccessibilityText)
                        .accessibilityHint("지금 적용된 필터를 알려줍니다")
                    if let recommendation = editor.autoEnhanceRecommendation {
                        VStack {
                            Text(recommendation.summaryText)
                                .font(.caption)
                                .accessibilityLabel(recommendation.summaryText)
                            Button(recommendation.buttonTitle) {
                                if let applied = editor.applyAutoEnhanceRecommendation() {
                                    presetIntensity.setIntensity(applied.intensity)
                                    recentPresets.record(applied.preset)
                                }
                            }
                            .accessibilityLabel(recommendation.accessibilityText)
                            .accessibilityHint("사진 밝기에 맞는 추천 필터를 한 번에 적용합니다")
                        }
                    }
                    HStack {
                        Text("필터 강도")
                        Slider(value: Binding(get: { presetIntensity.intensity }, set: { presetIntensity.setIntensity($0); editor.reapplyLastPreset(intensity: presetIntensity.intensity) }), in: 0...1)
                            .accessibilityLabel("필터 강도")
                            .accessibilityValue(presetIntensity.accessibilityValueText)
                            .accessibilityHint("선택한 필터가 적용되는 정도를 조절합니다")
                        Text(presetIntensity.percentText)
                        Button("강도 낮추기") { presetIntensity.stepIntensity(by: -0.1); editor.reapplyLastPreset(intensity: presetIntensity.intensity) }
                            .accessibilityHint("필터 강도를 10% 낮춥니다")
                        Button("강도 높이기") { presetIntensity.stepIntensity(by: 0.1); editor.reapplyLastPreset(intensity: presetIntensity.intensity) }
                            .accessibilityHint("필터 강도를 10% 높입니다")
                        if let preset = editor.lastAppliedPreset, abs(editor.lastAppliedIntensity - preset.recommendedIntensity) > 0.001 {
                            Button(editor.lastAppliedPreset?.recommendedIntensityTitle ?? "추천 강도 적용") { editor.applyRecommendedIntensity(); if let preset = editor.lastAppliedPreset { presetIntensity.setIntensity(preset.recommendedIntensity) } }
                                .accessibilityHint("선택한 필터의 추천 강도를 적용합니다")
                                .accessibilityLabel(preset.recommendedIntensityTitle)
                        }
                        ForEach(PresetIntensityModel.quickPresetValues, id: \.self) { value in
                            Button(presetIntensity.quickPresetButtonTitle(for: value)) { presetIntensity.setIntensity(value); editor.reapplyLastPreset(intensity: presetIntensity.intensity) }
                                .accessibilityAddTraits(presetIntensity.isQuickPresetSelected(value) ? [.isSelected] : [])
                                .accessibilityLabel(presetIntensity.quickPresetAccessibilityText(for: value))
                                .accessibilityHint("필터 강도를 바로 설정합니다")
                        }
                        Button(presetIntensity.resetButtonTitle) { presetIntensity.reset(); editor.reapplyLastPreset(intensity: presetIntensity.intensity) }
                            .accessibilityLabel(presetIntensity.resetAccessibilityText)
                            .accessibilityHint("필터 강도를 100%로 되돌립니다")
                    }
                    if !recentPresets.recent.isEmpty {
                        Text(recentPresets.recentCategorySummaryText)
                        if recentPresets.isVisible, let category = favoritePresets.selectedCategory, !recentPresets.recentNames(in: category).isEmpty {
                            Text(recentPresets.recentNamesShort(in: category))
                                .accessibilityLabel("\(category.displayName) 최근 사용 필터")
                        }
                        if let category = favoritePresets.selectedCategory, recentPresets.recentCount(in: category) > 0 {
                            Button("이 카테고리 최근 사용 지우기") { recentPresets.clearRecent(in: category) }
                        }
                        if let category = recentPresets.mostUsedRecentCategory {
                            Text("자주 쓰는 카테고리 \(category.displayName)")
                        }
                        Button(recentPresets.visibilityButtonTitle) { recentPresets.toggleVisibility() }
                            .accessibilityHint("최근 사용한 필터 목록을 보이거나 숨깁니다")
                    }
                    if recentPresets.isVisible && !recentPresets.recent.isEmpty {
                        HStack {
                            Text("최근 사용")
                                .accessibilityLabel("최근 사용한 필터")
                            ForEach(recentPresets.recent, id: \.self) { preset in
                                Button(recentPresets.buttonTitle(for: preset, isCurrent: editor.isPresetSelected(preset))) {
                                    editor.applyPreset(preset, intensity: presetIntensity.intensity)
                                    recentPresets.record(preset)
                                }
                                .accessibilityLabel(recentPresets.accessibilityText(for: preset, isCurrent: editor.isPresetSelected(preset)))
                                .accessibilityAddTraits(editor.isPresetSelected(preset) ? .isSelected : [])
                                .accessibilityHint("최근에 사용한 필터를 다시 적용합니다")
                            }
                            ForEach(RecentPresetModel.limitChoices, id: \.self) { value in
                                Button(recentPresets.limitButtonTitle(for: value)) { recentPresets.setLimit(value) }
                                    .accessibilityLabel(recentPresets.limitAccessibilityText(for: value))
                                    .accessibilityAddTraits(recentPresets.limit == value ? .isSelected : [])
                                    .accessibilityHint("최근 사용 필터를 몇 개까지 보여 줄지 바꿉니다")
                            }
                            Button(recentPresets.clearButtonTitle) { recentPresets.clear() }
                                .accessibilityLabel(recentPresets.clearAccessibilityText)
                                .accessibilityHint("최근 사용한 필터 기록을 지웁니다")
                        }
                    }
                    HStack {
                        TextField(favoritePresets.categorySearchHintText, text: Binding(get: { favoritePresets.searchText }, set: { favoritePresets.setSearchText($0) }))
                            .accessibilityLabel(favoritePresets.searchAccessibilityText)
                            .accessibilityHint("필터 이름으로 목록을 좁힙니다")
                        if !favoritePresets.searchText.isEmpty {
                            Button(favoritePresets.clearSearchButtonTitle) { favoritePresets.clearSearch() }
                                .accessibilityHint("검색어를 지우고 전체 필터를 보여 줍니다")
                        }
                        if let preset = editor.lastAppliedPreset {
                            Button("최근 필터 검색 \(preset.displayName)") { favoritePresets.setSearchText(preset.displayName) }
                        }
                    }
                    if !favoritePresets.recentSearchTerms.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                Text("최근 검색어")
                                ForEach(favoritePresets.recentSearchTerms, id: \.self) { term in
                                    Button(favoritePresets.recentSearchTermButtonTitle(term)) { favoritePresets.setSearchText(term) }
                                        .accessibilityLabel(favoritePresets.recentSearchTermAccessibilityText(term))
                                        .accessibilityHint("이 검색어로 필터 목록을 좁힙니다")
                                }
                                Button(favoritePresets.clearRecentSearchTermsButtonTitle) { favoritePresets.clearRecentSearchTerms() }
                                    .accessibilityHint("저장된 최근 검색어를 모두 지웁니다")
                            }
                        }
                    }
                    HStack {
                        Button(favoritePresets.randomButtonTitle(excluding: editor.selectedPreset)) {
                            var generator = SystemRandomNumberGenerator()
                            if let preset = favoritePresets.randomPreset(excluding: editor.selectedPreset, using: &generator) {
                                editor.applyPreset(preset, intensity: presetIntensity.intensity)
                                recentPresets.record(preset)
                            }
                        }
                        .accessibilityLabel(favoritePresets.randomAccessibilityText(excluding: editor.selectedPreset))
                        .accessibilityHint("지금 보이는 필터 중에서 하나를 골라 적용합니다")
                        if let category = favoritePresets.selectedCategory {
                            Button("이 카테고리 무작위 \(category.presets.count)개 중") {
                                if let preset = category.randomPreset(excluding: editor.selectedPreset) {
                                    editor.applyPreset(preset, intensity: presetIntensity.intensity)
                                    recentPresets.record(preset)
                                }
                            }
                            .accessibilityLabel("이 카테고리 무작위 필터 \(category.presets.count)개 중")
                        }
                        Button(favoritePresets.favoritesOnlyButtonTitle) { favoritePresets.toggleFavoritesOnly() }
                            .accessibilityAddTraits(favoritePresets.showsFavoritesOnly ? [.isSelected] : [])
                            .accessibilityLabel(favoritePresets.favoritesOnlyAccessibilityText)
                            .accessibilityHint("필터 목록 범위를 바꿉니다")
                        Button(favoritePresets.hidesOriginalPresetButtonTitle) { favoritePresets.toggleHidesOriginalPreset() }
                            .accessibilityAddTraits(favoritePresets.hidesOriginalPreset ? [.isSelected] : [])
                            .accessibilityLabel(favoritePresets.hidesOriginalPresetAccessibilityText)
                            .accessibilityHint("필터 목록에서 원본을 보이거나 숨깁니다")
                        Button(favoritePresets.sortFavoritesFirstTitle) { favoritePresets.toggleSortsFavoritesFirst() }
                            .accessibilityAddTraits(favoritePresets.sortsFavoritesFirst ? [.isSelected] : [])
                            .accessibilityLabel(favoritePresets.sortFavoritesFirstAccessibilityText)
                            .accessibilityHint("즐겨찾기 필터를 앞에 둘지 바꿉니다")
                        Button(favoritePresets.sortModeButtonTitle) { favoritePresets.cycleSortMode() }
                            .accessibilityLabel(favoritePresets.sortModeAccessibilityText)
                            .accessibilityHint("추천 순서, 이름순, 이름 역순을 차례로 바꿉니다")
                        Button(favoritePresets.listDensityButtonTitle) { favoritePresets.cycleListDensity() }
                            .accessibilityLabel(favoritePresets.listDensityAccessibilityText)
                            .accessibilityHint("필터 목록을 편하게 또는 촘촘하게 보여 줍니다")
                        if !favoritePresets.favorites.isEmpty {
                            Button(favoritePresets.clearAllButtonTitle) { favoritePresets.clearAll() }
                                .accessibilityLabel(favoritePresets.clearAllAccessibilityText)
                                .accessibilityHint("즐겨찾기한 필터를 모두 지웁니다")
                        }
                    }
                    HStack {
                            Button(editor.previousPresetTitle) { editor.applyPreviousPresetInCategory() }
                                .disabled(editor.lastAppliedPreset == nil)
                                .accessibilityLabel(editor.previousPresetTitle)
                            Button(editor.nextPresetTitle) { editor.applyNextPresetInCategory() }
                                .disabled(editor.lastAppliedPreset == nil)
                                .accessibilityLabel(editor.nextPresetTitle)
                            if let category = favoritePresets.selectedCategory, let first = category.firstPreset, let last = category.lastPreset {
                                Button(editor.lastAppliedPreset == first ? "✓ 처음 \(first.displayName)" : "처음 \(first.displayName)") { editor.applyPreset(first, intensity: presetIntensity.intensity); recentPresets.record(first) }
                                    .accessibilityLabel("처음 필터 \(first.displayName)")
                                Button(editor.lastAppliedPreset == last ? "✓ 마지막 \(last.displayName)" : "마지막 \(last.displayName)") { editor.applyPreset(last, intensity: presetIntensity.intensity); recentPresets.record(last) }
                                    .accessibilityLabel("마지막 필터 \(last.displayName)")
                            }
                            if let preset = editor.lastAppliedPreset {
                                Text("\(preset.displayName) \(preset.positionInCategoryText)")
                                    .font(.caption)
                                    .accessibilityLabel(preset.categoryAccessibilityText)
                            }
                            Button("다음 카테고리 \(favoritePresets.selectedCategory?.displayName ?? "전체")에서 \(favoritePresets.selectedCategory?.nextCategoryName ?? FilterCategory.basic.displayName)") { favoritePresets.cycleCategory() }
                                .accessibilityLabel("다음 카테고리 \(favoritePresets.selectedCategory?.nextCategoryName ?? FilterCategory.basic.displayName)")
                            Button("이전 카테고리 \(favoritePresets.selectedCategory?.previousCategoryName ?? FilterCategory.tree.displayName)") { favoritePresets.cycleCategoryBackward() }
                                .accessibilityLabel("이전 카테고리 \(favoritePresets.selectedCategory?.previousCategoryName ?? FilterCategory.tree.displayName)")
                            if let category = favoritePresets.selectedCategory {
                                Button("전체 카테고리 보기 \(FilterPreset.allCases.count)개") { favoritePresets.setCategory(nil) }
                                    .accessibilityLabel("전체 카테고리 보기 \(FilterPreset.allCases.count)개")
                                Button(favoritePresets.toggleAllFavoritesTitle(in: category)) { favoritePresets.toggleAllFavorites(in: category) }
                                Text(favoritePresets.favoriteProgressText(in: category))
                                if !favoritePresets.favoriteNames(in: category).isEmpty {
                                    Text(favoritePresets.favoriteNamesShort(in: category))
                                    .accessibilityLabel("\(category.displayName) 즐겨찾기 필터")
                                }
                            }
                        }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            Button(favoritePresets.categoryButtonTitle(for: nil)) { favoritePresets.setCategory(nil) }
                            ForEach(FilterCategory.allCases, id: \.self) { category in
                                Button(favoritePresets.favoriteCount(in: category) > 0 ? "\(favoritePresets.categoryButtonTitle(for: category)) ★\(favoritePresets.favoriteCount(in: category))" : favoritePresets.categoryButtonTitle(for: category)) { favoritePresets.setCategory(category) }
                                    .accessibilityAddTraits(favoritePresets.selectedCategory == category ? [.isSelected] : [])
                            }
                        }
                    }
                    if favoritePresets.selectedCategory != nil || !favoritePresets.searchText.isEmpty || favoritePresets.showsFavoritesOnly || favoritePresets.hidesOriginalPreset {
                        Button(favoritePresets.clearFiltersButtonTitle) { favoritePresets.clearFilters() }
                    }
                    if !favoritePresets.emptyCategoryMessage.isEmpty {
                        Text(favoritePresets.emptyCategoryMessage)
                    }
                    Text(favoritePresets.selectedCategory?.positionText ?? "전체 카테고리")
                            .accessibilityLabel(favoritePresets.selectedCategory?.positionText ?? "전체 카테고리")
                            Text(favoritePresets.visibleCategorySummaryText)
                        .font(.caption)
                        .accessibilityLabel("보이는 \(favoritePresets.categorySummaryText)")
                        if let category = favoritePresets.selectedCategory {
                            Text(category.presetNamesShortText)
                                .accessibilityLabel("\(category.displayName) 필터 목록")
                        }
                    if !favoritePresets.emptySearchMessage.isEmpty {
                        HStack {
                            Text(favoritePresets.emptySearchMessage)
                            Button("검색어 지우고 전체 보기") { favoritePresets.clearSearch() }
                                .accessibilityHint("검색어를 지우고 전체 필터를 보여 줍니다")
                        }
                    }
                    if !favoritePresets.emptyFavoritesMessage.isEmpty {
                        HStack {
                            Text(favoritePresets.emptyFavoritesMessage)
                            Button("전체 필터 보기") { favoritePresets.toggleFavoritesOnly() }
                                .accessibilityHint("즐겨찾기만 보기를 끄고 전체 필터를 보여 줍니다")
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: favoritePresets.listDensity.spacing) {
                            ForEach(favoritePresets.visiblePresets, id: \.self) { preset in
                                Button("\(editor.isPresetSelected(preset) ? "✓ " : "")\(favoritePresets.isFavorite(preset) ? "★ " : "")\(preset.categoryBadgeText)") {
                                    editor.applyPreset(preset, intensity: presetIntensity.intensity)
                                    recentPresets.record(preset)
                                    favoritePresets.recordCurrentSearchTerm()
                                }
                                .font(.system(size: favoritePresets.listDensity.fontSize))
                                .accessibilityLabel(favoritePresets.accessibilityText(for: preset, isCurrent: editor.isPresetSelected(preset)))
                                .accessibilityAddTraits(editor.isPresetSelected(preset) ? .isSelected : [])
                                .accessibilityHint("필터를 사진에 적용합니다")
                                Button(favoritePresets.favoriteToggleTitle(for: preset)) {
                                    favoritePresets.toggle(preset)
                                }
                                .accessibilityLabel(favoritePresets.favoriteToggleAccessibilityText(for: preset))
                                .accessibilityHint("이 필터를 즐겨찾기에 넣거나 뺍니다")
                            }
                        }
                    }
                    CustomPresetView(model: customPresets, editor: editor)
                } else {
                    PhotoLibraryManagerView(model: photoLibrary)
                }
            }
            .navigationTitle("사진 필터")
            .task(id: pickerItem) {
                guard let pickerItem else { return }
                if let data = try? await pickerItem.loadTransferable(type: Data.self) {
                    selection.load(data: data)
                }
            }
        }
    }
}
