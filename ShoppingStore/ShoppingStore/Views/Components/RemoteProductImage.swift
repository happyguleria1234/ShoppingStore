import UIKit
import SwiftUI
import Combine

/// Displays a remote product image using one shared memory + URL cache.
struct RemoteProductImage: View {
    enum ContentMode: Equatable {
        case fit
        case fill
    }

    let url: String
    var contentMode: ContentMode = .fill

    @StateObject private var loader = ProductImageLoader()

    var body: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode == .fit ? .fit : .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            } else if loader.isLoading {
                ZStack {
                    Color(.secondarySystemBackground)
                    ProgressView()
                }
            } else {
                placeholder
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.secondarySystemBackground))
        .clipped()
        .task(id: url) {
            await loader.load(urlString: url)
        }
    }

    private var placeholder: some View {
        ZStack {
            Color(.secondarySystemBackground)
            Image(systemName: "photo")
                .font(.system(size: 28))
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Shared image pipeline

@MainActor
final class ProductImageCache {
    static let shared = ProductImageCache()

    private let memoryCache = NSCache<NSURL, UIImage>()
    private let session: URLSession
    private var inFlight: [URL: Task<UIImage?, Never>] = [:]
    private var prefetchTasks: [URL: Task<Void, Never>] = [:]

    private init() {
        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 140 * 1024 * 1024

        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .useProtocolCachePolicy
        configuration.urlCache = URLCache(
            memoryCapacity: 40 * 1024 * 1024,
            diskCapacity: 250 * 1024 * 1024,
            diskPath: "ProductImageURLCache"
        )
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 45
        session = URLSession(configuration: configuration)
    }

    func image(for url: URL) async -> UIImage? {
        let key = url as NSURL

        if let cachedImage = memoryCache.object(forKey: key) {
            return cachedImage
        }

        if let existingTask = inFlight[url] {
            return await existingTask.value
        }

        let requestTask = Task<UIImage?, Never> {
            defer { inFlight[url] = nil }

            do {
                var request = URLRequest(url: url)
                request.cachePolicy = .returnCacheDataElseLoad
                request.setValue("image/*", forHTTPHeaderField: "Accept")

                let (data, response) = try await session.data(for: request)

                guard
                    let httpResponse = response as? HTTPURLResponse,
                    (200...299).contains(httpResponse.statusCode),
                    let decodedImage = UIImage(data: data)
                else {
                    return nil
                }

                memoryCache.setObject(decodedImage, forKey: key, cost: data.count)
                return decodedImage
            } catch {
                return nil
            }
        }

        inFlight[url] = requestTask
        return await requestTask.value
    }

    /// Keeps adjacent-card requests alive and shares them with visible image views.
    func prefetch(_ strings: [String]) {
        for string in strings {
            guard
                let url = URL(string: string),
                url.scheme == "https" || url.scheme == "http",
                memoryCache.object(forKey: url as NSURL) == nil,
                inFlight[url] == nil,
                prefetchTasks[url] == nil
            else {
                continue
            }

            let task = Task { [weak self] in
                guard let self else { return }
                _ = await self.image(for: url)
                self.prefetchTasks[url] = nil
            }
            prefetchTasks[url] = task
        }
    }
}

// MARK: - Per-view loading state

@MainActor
private final class ProductImageLoader: ObservableObject {
    @Published private(set) var image: UIImage?
    @Published private(set) var isLoading = false

    private var activeURL: String?

    func load(urlString: String) async {
        // Retry a previous failure when the view becomes visible again.
        guard activeURL != urlString || (image == nil && !isLoading) else { return }

        activeURL = urlString
        image = nil
        isLoading = true

        defer {
            if activeURL == urlString {
                isLoading = false
            }
        }

        guard
            let url = URL(string: urlString),
            url.scheme == "https" || url.scheme == "http"
        else {
            image = nil
            return
        }

        let loadedImage = await ProductImageCache.shared.image(for: url)

        // A recycled LazyHStack cell may have been assigned a different URL
        // while the previous request was suspended.
        guard activeURL == urlString, !Task.isCancelled else { return }
        image = loadedImage
    }
}
