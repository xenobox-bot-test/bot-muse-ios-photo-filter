import Foundation
import SwiftUI

public struct PhotoAlbumRenameView: View {
    @ObservedObject private var model: PhotoLibraryModel
    @State private var selectedAlbum: String?
    @State private var newAlbumName = ""

    public init(model: PhotoLibraryModel) {
        self.model = model
    }

    private var effectiveAlbum: String? {
        if let selectedAlbum, model.library.albums.contains(selectedAlbum) {
            return selectedAlbum
        }
        return model.library.albums.first
    }

    private var trimmedNewName: String {
        newAlbumName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var body: some View {
        if let album = effectiveAlbum {
            VStack(alignment: .leading, spacing: 8) {
                Text("앨범 이름 바꾸기")
                    .font(.headline)
                Picker("이름을 바꿀 앨범", selection: Binding(get: { effectiveAlbum }, set: { selectedAlbum = $0 })) {
                    ForEach(model.library.albums, id: \.self) { name in
                        Text("\(name) 사진 \(model.photoCount(inAlbum: name))개").tag(String?.some(name))
                    }
                }
                .accessibilityHint("이름을 바꿀 앨범을 고릅니다")
                TextField("새 앨범 이름", text: $newAlbumName)
                    .accessibilityLabel("새 앨범 이름")
                    .accessibilityHint("앨범 사진 \(model.photoCount(inAlbum: album))개가 함께 옮겨집니다")
                Button("\(album) 앨범 이름 바꾸기") {
                    let renamed = model.renameAlbum(from: album, to: trimmedNewName)
                    if renamed > 0 {
                        selectedAlbum = trimmedNewName
                        newAlbumName = ""
                    }
                }
                .disabled(trimmedNewName.isEmpty || trimmedNewName == album)
                .accessibilityLabel("\(album) 앨범 이름 바꾸기, 사진 \(model.photoCount(inAlbum: album))개")
                .accessibilityHint("이 앨범의 모든 사진을 새 이름으로 옮깁니다")
            }
        }
    }
}
