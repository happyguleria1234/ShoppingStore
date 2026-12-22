import SwiftUI
import UIKit
import CoreImage

/// A horizontally paged product preview with swipe-to-details and swipe-to-dismiss.
struct ProductQuickView: View {
    // MARK: - Inputs

    let products: [StoreProduct]
    let product: StoreProduct
    let isFavourite: (StoreProduct) -> Bool
    let namespace: Namespace.ID
    let isDetailTransitionSource: Bool
    let onClose: () -> Void
    let onSelectProduct: (StoreProduct) -> Void
    let onViewDetails: (StoreProduct) -> Void
    let onAddToBag: (StoreProduct) -> Void
    let onToggleFavourite: (StoreProduct) -> Void

    // MARK: - State

    @State private var activeProductID: Int?
    @State private var verticalDrag: CGFloat = 0
    @State private var isDismissing = false
    @State private var backgroundGradientColors: [Color] = [.black, Color(.darkGray), .black]
    @State private var paletteTask: Task<Void, Never>?

    // MARK: - Configuration

    private let detailsSwipeThreshold: CGFloat = 85
    private let dismissSwipeThreshold: CGFloat = 130

    // MARK: - Body

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(proxy.size.width - 64, 520)
            let cardHeight = proxy.size.height * 0.74
            let dragProgress = min(abs(verticalDrag) / max(proxy.size.height, 1), 1)
            let backgroundFadeProgress = min(
                max(verticalDrag, 0) / max(proxy.size.height * 0.35, 1),
                1
            )
            let rawDetailsRevealProgress = min(
                max(-verticalDrag, 0) / max(proxy.size.height * 0.42, 1),
                1
            )
            let detailsRevealProgress = 1 - pow(1 - rawDetailsRevealProgress, 2)

            ZStack(alignment: .top) {
                backgroundLayer(
                    size: proxy.size,
                    backgroundFadeProgress: backgroundFadeProgress,
                    detailsRevealProgress: detailsRevealProgress
                )

                Color(.systemBackground)
                    .ignoresSafeArea()
                    .opacity(detailsRevealProgress)
                    .allowsHitTesting(false)

                carouselContent(
                    size: proxy.size,
                    cardWidth: cardWidth,
                    cardHeight: cardHeight,
                    dragProgress: dragProgress,
                    detailsRevealProgress: detailsRevealProgress
                )
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(Rectangle())
            .onAppear {
                activeProductID = product.id
            }
            .onChange(of: product.id) { _, newID in
                guard activeProductID != newID else { return }
                activeProductID = newID
            }
            .onChange(of: activeProductID) { _, _ in
                updateBackgroundPalette()
            }
            .onAppear {
                updateBackgroundPalette()
            }
            .onDisappear {
                paletteTask?.cancel()
            }
            .simultaneousGesture(verticalDragGesture(screenHeight: proxy.size.height))
        }
        .ignoresSafeArea()
    }

    // MARK: - Background

    private func backgroundLayer(
        size: CGSize,
        backgroundFadeProgress: CGFloat,
        detailsRevealProgress: CGFloat
    ) -> some View {
        LinearGradient(
            colors: backgroundGradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(width: size.width, height: size.height)
        .overlay {
            LinearGradient(
                colors: [
                    Color.black.opacity(0.28),
                    Color.black.opacity(0.12),
                    Color.black.opacity(0.42)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
        .opacity(1 - max(backgroundFadeProgress, detailsRevealProgress))
        .animation(.easeInOut(duration: 0.45), value: backgroundGradientColors)
    }

    // MARK: - Remote Image Colour Extraction

    private func updateBackgroundPalette() {
        guard
            let activeID = activeProductID,
            let activeProduct = products.first(where: { $0.id == activeID }),
            let imageURL = URL(string: activeProduct.imageURL)
        else {
            return
        }

        paletteTask?.cancel()
        paletteTask = Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: imageURL)
                guard !Task.isCancelled,
                      let image = UIImage(data: data),
                      let dominantColor = Self.dominantColor(from: image) else {
                    return
                }

                let colors = Self.gradientColors(from: dominantColor)
                await MainActor.run {
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeInOut(duration: 0.45)) {
                        backgroundGradientColors = colors
                    }
                }
            } catch {
                // Keep the previous palette if the remote image cannot be loaded.
            }
        }
    }

    private static func dominantColor(from image: UIImage) -> UIColor? {
        guard let inputImage = CIImage(image: image) else { return nil }

        let extent = inputImage.extent
        let filter = CIFilter(name: "CIAreaAverage")
        filter?.setValue(inputImage, forKey: kCIInputImageKey)
        filter?.setValue(CIVector(cgRect: extent), forKey: kCIInputExtentKey)

        guard let outputImage = filter?.outputImage else { return nil }

        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: [.workingColorSpace: NSNull()])
        context.render(
            outputImage,
            toBitmap: &pixel,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: CGColorSpaceCreateDeviceRGB()
        )

        return UIColor(
            red: CGFloat(pixel[0]) / 255,
            green: CGFloat(pixel[1]) / 255,
            blue: CGFloat(pixel[2]) / 255,
            alpha: 1
        )
    }

    private static func gradientColors(from color: UIColor) -> [Color] {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 1

        color.getHue(
            &hue,
            saturation: &saturation,
            brightness: &brightness,
            alpha: &alpha
        )

        let base = UIColor(
            hue: hue,
            saturation: min(saturation * 1.12, 0.85),
            brightness: min(max(brightness, 0.22), 0.62),
            alpha: 1
        )
        let lighter = base.withAlphaComponent(1)
        let darker = UIColor(
            hue: hue,
            saturation: min(saturation * 1.18, 0.92),
            brightness: max(brightness * 0.42, 0.08),
            alpha: 1
        )

        return [Color(lighter), Color(base), Color(darker)]
    }

    // MARK: - Carousel

    private func carouselContent(
        size: CGSize,
        cardWidth: CGFloat,
        cardHeight: CGFloat,
        dragProgress: CGFloat,
        detailsRevealProgress: CGFloat
    ) -> some View {
        VStack(spacing: 0) {
            header

            ScrollView(.horizontal) {
                LazyHStack(spacing: 14) {
                    ForEach(products) { item in
                        quickViewCard(
                            for: item,
                            cardWidth: cardWidth,
                            cardHeight: cardHeight,
                            dragProgress: dragProgress,
                            detailsRevealProgress: detailsRevealProgress
                        )
                        .id(item.id)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, (size.width - cardWidth) / 2)
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $activeProductID, anchor: .center)
            .frame(height: cardHeight)
            .onChange(of: activeProductID) { _, newID in
                handleProductSelection(newID)
            }

            Spacer(minLength: 0)
        }
        .padding(.top, size.height * 0.105)
    }

    @ViewBuilder
    private func quickViewCard(
        for item: StoreProduct,
        cardWidth: CGFloat,
        cardHeight: CGFloat,
        dragProgress: CGFloat,
        detailsRevealProgress: CGFloat
    ) -> some View {
        let isSelected = item.id == activeProductID
        let cardScale: CGFloat = isSelected
            ? 1 - dragProgress * 0.035 - detailsRevealProgress * 0.10
            : 1
        let cardOpacity: CGFloat = isSelected
            ? 1 - detailsRevealProgress * 0.92
            : 1

        ProductQuickViewCard(
            product: item,
            cardHeight: cardHeight,
            isFavourite: isFavourite(item),
            namespace: namespace,
            isDetailTransitionSource: isDetailTransitionSource,
            onViewDetails: { onViewDetails(item) },
            onAddToBag: { onAddToBag(item) },
            onToggleFavourite: { onToggleFavourite(item) }
        )
        .frame(width: cardWidth, height: cardHeight)
        .offset(y: isSelected ? verticalDrag : 0)
        .scaleEffect(cardScale, anchor: .top)
        .opacity(cardOpacity)
        .zIndex(isSelected ? 1 : 0)
    }

    private func handleProductSelection(_ newID: Int?) {
        guard
            let newID,
            let selected = products.first(where: { $0.id == newID })
        else {
            return
        }

        onSelectProduct(selected)

        // Prefetch adjacent images to avoid blank cards during horizontal paging.
        let currentIndex = products.firstIndex(where: { $0.id == newID }) ?? 0
        let nearbyURLs = [currentIndex - 1, currentIndex + 1].compactMap { index -> String? in
            guard products.indices.contains(index) else { return nil }
            return products[index].imageURL
        }

        ProductImageCache.shared.prefetch(nearbyURLs)
    }

    // MARK: - Gestures

    private func verticalDragGesture(screenHeight: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .local)
            .onChanged { value in
                guard !isDismissing else { return }

                let horizontalDistance = abs(value.translation.width)
                let verticalDistance = value.translation.height
                guard abs(verticalDistance) > horizontalDistance * 1.15 else { return }

                verticalDrag = verticalDistance > 0 ? verticalDistance : verticalDistance * 0.52
            }
            .onEnded { value in
                guard !isDismissing else { return }

                let horizontalDistance = abs(value.translation.width)
                let verticalDistance = value.translation.height

                guard abs(verticalDistance) > horizontalDistance * 1.15 else {
                    resetDrag()
                    return
                }

                if verticalDistance < -detailsSwipeThreshold {
                    openSelectedProductDetails()
                } else if verticalDistance > dismissSwipeThreshold ||
                            value.predictedEndTranslation.height > screenHeight * 0.30 {
                    dismissQuickView(screenHeight: screenHeight)
                } else {
                    resetDrag()
                }
            }
    }

    private func openSelectedProductDetails() {
        guard
            let selected = products.first(where: { $0.id == activeProductID }) ?? products.first
        else {
            resetDrag()
            return
        }

        withAnimation(.spring(response: 0.60, dampingFraction: 0.92)) {
            verticalDrag = 0
            onViewDetails(selected)
        }
    }

    private func resetDrag() {
        withAnimation(.interactiveSpring(response: 0.38, dampingFraction: 0.82)) {
            verticalDrag = 0
        }
    }

    private func dismissQuickView(screenHeight: CGFloat) {
        isDismissing = true

        withAnimation(
            .spring(response: 0.42, dampingFraction: 0.88),
            completionCriteria: .logicallyComplete
        ) {
            verticalDrag = screenHeight
        } completion: {
            onClose()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(.black)
                    .frame(width: 46, height: 46)
                    .background(.white.opacity(0.48), in: Circle())
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.35), lineWidth: 1)
                    }
            }

            Spacer()

            VStack(spacing: 3) {
                Text("Women's Dresses")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)

                Text("\(products.count) items")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.82))
            }

            Spacer()

            Color.clear
                .frame(width: 46, height: 46)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 38)
    }
}

// MARK: - Product Quick View Card

private struct ProductQuickViewCard: View {
    let product: StoreProduct
    let cardHeight: CGFloat
    let isFavourite: Bool
    let namespace: Namespace.ID
    let isDetailTransitionSource: Bool
    let onViewDetails: () -> Void
    let onAddToBag: () -> Void
    let onToggleFavourite: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            dragIndicator
            cardHeader
            productImage
            priceAndRating
            colorInformation
            actionButtons
        }
        .frame(height: cardHeight, alignment: .top)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
        .shadow(color: .black.opacity(0.22), radius: 22, y: 12)
    }

    // MARK: - Card Sections

    private var dragIndicator: some View {
        Capsule()
            .fill(Color(.systemGray3))
            .frame(width: 58, height: 7)
            .padding(.top, 15)
            .padding(.bottom, 25)
    }

    private var cardHeader: some View {
        HStack(spacing: 14) {
            Text(product.name)
                .font(.system(size: 18, weight: .regular))
                .lineLimit(1)

            Spacer(minLength: 2)

            ShareLink(item: "\(product.brand) — \(product.name)") {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(.primary)
                    .frame(width: 38, height: 42)
            }

            Button(action: onToggleFavourite) {
                Image(systemName: isFavourite ? "heart.fill" : "heart")
                    .font(.system(size: 27, weight: .medium))
                    .foregroundStyle(isFavourite ? .red : .primary)
                    .frame(width: 38, height: 42)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private var productImage: some View {
        RemoteProductImage(url: product.imageURL, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .frame(height: cardHeight * 0.52)
            .background(Color(.secondarySystemBackground))
            .clipped()
            .matchedGeometryEffect(
                id: "product-image-\(product.id)",
                in: namespace,
                isSource: isDetailTransitionSource
            )
            .accessibilityLabel(product.name)
            .accessibilityHint("Swipe up to view product details")
    }

    private var priceAndRating: some View {
        HStack(alignment: .center) {
            ProductPriceView(product: product, compact: false)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "star")
                Text(product.rating, format: .number.precision(.fractionLength(1)))
            }
            .font(.system(size: 14, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 7)
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
    }

    private var colorInformation: some View {
        HStack {
            Text("Color: Khaki")
                .font(.system(size: 14))
                .foregroundStyle(.primary)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 14)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: onViewDetails) {
                Text("View details")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        Color(.systemBackground),
                        in: RoundedRectangle(cornerRadius: 7)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(Color.primary, lineWidth: 1.5)
                    }
            }
            .buttonStyle(.plain)

            Button(action: onAddToBag) {
                Text("Add to bag")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(StoreStyle.merlot, in: RoundedRectangle(cornerRadius: 7))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 22)
    }
}
