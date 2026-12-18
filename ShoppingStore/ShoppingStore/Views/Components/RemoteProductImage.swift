import SwiftUI
import Combine
import UIKit

/// Cached remote product image shared by carousel cards and product details.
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
                GeometryReader { proxy in
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode == .fit ? .fit : .fill)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                }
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
        .accessibilityHidden(true)
        .task(id: url) {
            await loader.load(url: url)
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

/// Memory cache and lightweight prefetching prevent blank cards while paging.
@MainActor
final class ProductImageCache {
    static let shared = ProductImageCache()

    private let cache = NSCache<NSURL, UIImage>()
    private var inFlight: [URL: Task<UIImage?, Never>] = [:]

    private init() {
        cache.countLimit = 80
        cache.totalCostLimit = 100 * 1024 * 1024
    }

    func image(for url: URL) async -> UIImage? {
        let key = url as NSURL
        if let cached = cache.object(forKey: key) { return cached }

        if let task = inFlight[url] {
            return await task.value
        }

        let task = Task<UIImage?, Never> {
            defer { inFlight[url] = nil }
            do {
                var request = URLRequest(url: url)
                request.cachePolicy = .returnCacheDataElseLoad
                request.timeoutInterval = 25
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let response = response as? HTTPURLResponse,
                      (200...299).contains(response.statusCode),
                      let image = UIImage(data: data) else { return nil }
                cache.setObject(image, forKey: key, cost: data.count)
                return image
            } catch {
                return nil
            }
        }
        inFlight[url] = task
        return await task.value
    }

    func prefetch(_ strings: [String]) {
        for string in strings {
            guard let url = URL(string: string),
                  cache.object(forKey: url as NSURL) == nil,
                  inFlight[url] == nil else { continue }
            let task = Task { [weak self] in
                _ = await self?.image(for: url)
            }
            // Retain prefetch tasks through the in-flight image task.
            _ = task
        }
    }
}

@MainActor
private final class ProductImageLoader: ObservableObject {
    @Published private(set) var image: UIImage?
    @Published private(set) var isLoading = false

    func load(url string: String) async {
        isLoading = true
        guard let url = URL(string: string) else {
            image = nil
            isLoading = false
            return
        }

        if let cached = await ProductImageCache.shared.image(for: url) {
            image = cached
        } else {
            image = nil
        }
        isLoading = false
    }
}
