import SwiftUI
import PencilKit
import Observation

/// A saved artwork: the drawing (to rebuild its melody) and its chapter.
struct Artwork: Codable, Identifiable {
    let id: UUID
    let phase: Int
    let date: Date
    let drawingData: Data
    let canvasWidth: Double
    let canvasHeight: Double

    var canvasSize: CGSize { CGSize(width: canvasWidth, height: canvasHeight) }
    var drawing: PKDrawing { (try? PKDrawing(data: drawingData)) ?? PKDrawing() }
}

/// Persists artworks in Documents/Artworks, one JSON file each.
@MainActor
@Observable
final class ArtworkStore {
    static let shared = ArtworkStore()

    private(set) var artworks: [Artwork] = []
    private var thumbnails: [UUID: UIImage] = [:]
    @ObservationIgnored private var rendering: Set<UUID> = []

    private let folder: URL = {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = documents.appendingPathComponent("Artworks", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    private init() {
        load()
    }

    func save(drawing: PKDrawing, phase: Int, canvasSize: CGSize) {
        guard !drawing.strokes.isEmpty else { return }
        let artwork = Artwork(id: UUID(), phase: phase, date: Date(), drawingData: drawing.dataRepresentation(),
                              canvasWidth: canvasSize.width, canvasHeight: canvasSize.height)
        do {
            let data = try JSONEncoder().encode(artwork)
            try data.write(to: fileURL(for: artwork.id), options: .atomic)
            artworks.insert(artwork, at: 0)
        } catch {
            print("Could not save artwork: \(error)")
        }
    }

    func delete(_ artwork: Artwork) {
        try? FileManager.default.removeItem(at: fileURL(for: artwork.id))
        artworks.removeAll { $0.id == artwork.id }
        thumbnails[artwork.id] = nil
    }

    /// Drawing image on a transparent background, always in light mode.
    /// Rendered in the background and cached; returns nil until ready.
    func image(for artwork: Artwork) -> UIImage? {
        if let cached = thumbnails[artwork.id] { return cached }
        guard !rendering.contains(artwork.id) else { return nil }
        rendering.insert(artwork.id)
        let id = artwork.id
        let data = artwork.drawingData
        let rect = CGRect(origin: .zero, size: artwork.canvasSize)
        Task.detached(priority: .userInitiated) {
            var image = UIImage()
            UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
                let drawing = (try? PKDrawing(data: data)) ?? PKDrawing()
                image = drawing.image(from: rect, scale: 1.5)
            }
            await MainActor.run {
                self.rendering.remove(id)
                self.thumbnails[id] = image
            }
        }
        return nil
    }

    private func load() {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        artworks = files
            .filter { $0.pathExtension == "json" }
            .compactMap { try? JSONDecoder().decode(Artwork.self, from: Data(contentsOf: $0)) }
            .sorted { $0.date > $1.date }
    }

    private func fileURL(for id: UUID) -> URL {
        folder.appendingPathComponent("\(id.uuidString).json")
    }
}
