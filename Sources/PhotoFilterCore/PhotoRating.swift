import Foundation

extension PhotoItem {
    public var ratingText: String {
        rating == 0 ? "별점 없음" : "별점 \(rating)점"
    }

    public var starText: String {
        String(repeating: "★", count: rating) + String(repeating: "☆", count: 5 - rating)
    }
}

extension PhotoLibrary {
    public var ratedPhotos: [PhotoItem] {
        photos.filter { $0.rating > 0 }
    }

    public var topRatedPhotos: [PhotoItem] {
        ratedPhotos.sorted {
            if $0.rating != $1.rating { return $0.rating > $1.rating }
            return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
        }
    }

    public var averageRating: Double {
        guard !ratedPhotos.isEmpty else { return 0 }
        return Double(ratedPhotos.reduce(0) { $0 + $1.rating }) / Double(ratedPhotos.count)
    }

    public var ratingSummaryText: String {
        guard !ratedPhotos.isEmpty else { return "별점을 매긴 사진이 없어요" }
        return "별점 매긴 사진 \(ratedPhotos.count)개, 평균 \(String(format: "%.1f", averageRating))점"
    }
}
