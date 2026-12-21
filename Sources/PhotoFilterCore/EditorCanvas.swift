import CoreImage
import Foundation
import SwiftUI

@MainActor
public final class PhotoEditorModel: ObservableObject {
    @Published public var settings: FilterSettings
    @Published public var comparisonFraction: Double
    public let original: CIImage
    private let pipeline = FilterPipeline()
    private let context = CIContext()

    public init(original: CIImage, settings: FilterSettings = .identity, comparisonFraction: Double = 0.5) {
        self.original = original
        self.settings = settings
        self.comparisonFraction = min(max(comparisonFraction, 0), 1)
    }

    public var edited: CIImage {
        pipeline.apply(settings, to: original)
    }

    public func applyPreset(_ preset: FilterPreset) {
        settings = preset.settings
    }

    public func setComparisonFraction(_ value: Double) {
        comparisonFraction = min(max(value, 0), 1)
    }

    public func render(_ image: CIImage) -> CGImage? {
        context.createCGImage(image, from: image.extent)
    }
}

public struct PhotoEditorCanvas: View {
    @ObservedObject private var model: PhotoEditorModel

    public init(model: PhotoEditorModel) {
        self.model = model
    }

    public var body: some View {
        VStack(spacing: 16) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    imageView(model.edited)
                    imageView(model.original)
                        .frame(width: geometry.size.width * model.comparisonFraction)
                        .clipped()
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 2)
                        .offset(x: geometry.size.width * model.comparisonFraction)
                }
            }
            .aspectRatio(4 / 3, contentMode: .fit)
            Slider(value: Binding(get: { model.comparisonFraction }, set: { model.setComparisonFraction($0) }), in: 0...1)
            sliderRow("노출", value: $model.settings.exposure, range: -2...2)
            sliderRow("대비", value: $model.settings.contrast, range: 0.5...1.5)
            sliderRow("채도", value: $model.settings.saturation, range: 0...2)
        }
        .padding()
    }

    @ViewBuilder
    private func imageView(_ image: CIImage) -> some View {
        if let rendered = model.render(image) {
            Image(decorative: rendered, scale: 1)
                .resizable()
                .scaledToFill()
        } else {
            Color.gray
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        HStack {
            Text(title)
                .frame(width: 44, alignment: .leading)
            Slider(value: value, in: range)
        }
    }
}
