import SwiftUI

public struct PhotoMoveAlbumView: View {
    @ObservedObject private var model: PhotoLibraryModel
    @State private var destinationAlbum = ""
    @State private var statusText = "옮길 앨범을 입력해 주세요"

    public init(model: PhotoLibraryModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("옮길 앨범", text: $destinationAlbum)
                .accessibilityLabel("옮길 앨범 이름")
            Text(statusText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.library.photos.isEmpty {
                Text("옮길 사진이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.library.photos) { photo in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(photo.title)
                            Text(photo.album)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("옮기기") {
                            if model.move(photo, toAlbum: destinationAlbum) {
                                statusText = "\(photo.title) 사진을 \(destinationAlbum.trimmingCharacters(in: .whitespacesAndNewlines)) 앨범으로 옮겼어요"
                            } else {
                                statusText = model.errorMessage ?? "사진을 옮길 수 없어요"
                            }
                        }
                        .accessibilityLabel("\(photo.title) 사진을 입력한 앨범으로 옮기기")
                    }
                    .accessibilityElement(children: .contain)
                }
            }
        }
    }
}
