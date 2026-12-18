import SwiftUI
import UIKit

/// A horizontally paged product preview with swipe-to-details and swipe-to-dismiss.
struct ProductQuickView: View {
    let products: [StoreProduct]
    let product: StoreProduct
    let isFavourite: (StoreProduct) -> Bool
    let namespace: Namespace.ID
    let onClose: () -> Void
    let onSelectProduct: (StoreProduct) -> Void
    let onViewDetails: (StoreProduct) -> Void
    let onAddToBag: (StoreProduct) -> Void
    let onToggleFavourite: (StoreProduct) -> Void

    @State private var activeProductID: Int?
    @State private var verticalDrag: CGFloat = 0
    @State private var isDismissing = false
    @State private var backdropColor = Color(red: 0.22, green: 0.24, blue: 0.28)

    private let detailsSwipeThreshold: CGFloat = 85
    private let dismissSwipeThreshold: CGFloat = 130

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(proxy.size.width - 64, 520)
            let cardHeight = proxy.size.height * 0.74
            let dragProgress = min(abs(verticalDrag) / max(proxy.size.height, 1), 1)

            ZStack(alignment: .top) {
                // Reuse the selected product photo as a blurred ambient backdrop.
                // This preserves multiple tones from the image (like the navy,
                // plum and warm brown tones in the reference) instead of using
                // one flat dominant garment colour.
                if let activeProduct = products.first(where: { $0.id == activeProductID }) {
                    RemoteProductImage(url: activeProduct.imageURL, contentMode: .fill)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .blur(radius: 58)
                        .scaleEffect(1.28)
                        .overlay(Color.black.opacity(0.48))
                        .overlay {
                            LinearGradient(
                                colors: [
                                    Color.black.opacity(0.48),
                                    Color.black.opacity(0.18),
                                    Color.black.opacity(0.36)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                        .ignoresSafeArea()
                        .transition(.opacity)
                } else {
                    Color.black.ignoresSafeArea()
                }

                VStack(spacing: 0) {
                    header

                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 14) {
                            ForEach(products) { item in
                                ProductQuickViewCard(
                                    product: item,
                                    cardHeight: cardHeight,
                                    isFavourite: isFavourite(item),
                                    namespace: namespace,
                                    onViewDetails: { onViewDetails(item) },
                                    onAddToBag: { onAddToBag(item) },
                                    onToggleFavourite: { onToggleFavourite(item) }
                                )
                                .frame(width: cardWidth, height: cardHeight)
                                .id(item.id)
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.horizontal, (proxy.size.width - cardWidth) / 2)
                    }
                    .scrollIndicators(.hidden)
                    .scrollTargetBehavior(.viewAligned)
                    .scrollPosition(id: $activeProductID)
                    .frame(height: cardHeight)
                    .onChange(of: activeProductID) { _, newID in
                        guard let newID,
                              let selected = products.first(where: { $0.id == newID }) else { return }
                        onSelectProduct(selected)

                        // Warm the next and previous cards before the user
                        // pages to them, avoiding blank image areas mid-swipe.
                        let currentIndex = products.firstIndex(where: { $0.id == newID }) ?? 0
                        let nearbyURLs = [currentIndex - 1, currentIndex + 1]
                            .compactMap { index -> String? in
                                guard products.indices.contains(index) else { return nil }
                                return products[index].imageURL
                            }
                        ProductImageCache.shared.prefetch(nearbyURLs)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.top, proxy.size.height * 0.105)
                .offset(y: verticalDrag)
                .scaleEffect(1 - dragProgress * 0.035, anchor: .top)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(Rectangle())
            .onAppear { activeProductID = product.id }
            .onChange(of: product.id) { _, newID in
                guard activeProductID != newID else { return }
                activeProductID = newID
            }
            .task(id: activeProductID) {
                guard let id = activeProductID,
                      let activeProduct = products.first(where: { $0.id == id }) else { return }
                await updateBackdrop(for: activeProduct)
            }
            // Vertical swipes are handled here; horizontal product paging remains
            // handled by the horizontal ScrollView.
            .simultaneousGesture(
                DragGesture(minimumDistance: 12, coordinateSpace: .local)
                    .onChanged { value in
                        guard !isDismissing else { return }
                        let dx = abs(value.translation.width)
                        let dy = value.translation.height
                        guard abs(dy) > dx * 1.15 else { return }
                        verticalDrag = dy > 0 ? dy : dy * 0.22
                    }
                    .onEnded { value in
                        guard !isDismissing else { return }
                        let dx = abs(value.translation.width)
                        let dy = value.translation.height
                        guard abs(dy) > dx * 1.15 else {
                            resetDrag()
                            return
                        }

                        if dy < -detailsSwipeThreshold {
                            openSelectedProductDetails()
                        } else if dy > dismissSwipeThreshold ||
                                    value.predictedEndTranslation.height > proxy.size.height * 0.30 {
                            dismissQuickView(screenHeight: proxy.size.height)
                        } else {
                            resetDrag()
                        }
                    }
            )
        }
        .ignoresSafeArea()
    }

    private func openSelectedProductDetails() {
        guard let selected = products.first(where: { $0.id == activeProductID }) ?? products.first else {
            resetDrag()
            return
        }

        // Trigger the detail layer and reset the interactive drag in one
        // transaction so matchedGeometryEffect can animate the product image
        // directly from this card into the detail gallery.
        withAnimation(.spring(response: 0.52, dampingFraction: 0.88)) {
            verticalDrag = 0
            onViewDetails(selected)
        }
    }

    @MainActor
    private func updateBackdrop(for product: StoreProduct) async {
        guard let url = URL(string: product.imageURL),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let image = UIImage(data: data),
              let cgImage = image.cgImage else { return }

        // Sample the central garment area instead of the full image so a
        // white studio background does not wash out the extracted color.
        let cropRect = CGRect(
            x: CGFloat(cgImage.width) * 0.25,
            y: CGFloat(cgImage.height) * 0.25,
            width: CGFloat(cgImage.width) * 0.5,
            height: CGFloat(cgImage.height) * 0.5
        )
        let sampleImage = cgImage.cropping(to: cropRect) ?? cgImage

        let sampleWidth = 24
        let sampleHeight = 24
        let bytesPerRow = sampleWidth * 4
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: sampleWidth,
            height: sampleHeight,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return }

        context.interpolationQuality = .medium
        context.draw(sampleImage, in: CGRect(x: 0, y: 0, width: sampleWidth, height: sampleHeight))
        guard let pixelData = context.data else { return }

        // Find the dominant saturated garment hue, ignoring white/grey studio
        // backgrounds. Darken it to create the rich backdrop used in the reference.
        var hueCounts = Array(repeating: 0, count: 24)
        var hueSaturation = Array(repeating: CGFloat.zero, count: 24)
        var hueBrightness = Array(repeating: CGFloat.zero, count: 24)

        for y in 0..<sampleHeight {
            for x in 0..<sampleWidth {
                let offset = y * bytesPerRow + x * 4
                let red = CGFloat(pixelData.load(fromByteOffset: offset, as: UInt8.self)) / 255
                let green = CGFloat(pixelData.load(fromByteOffset: offset + 1, as: UInt8.self)) / 255
                let blue = CGFloat(pixelData.load(fromByteOffset: offset + 2, as: UInt8.self)) / 255

                var hue: CGFloat = 0
                var saturation: CGFloat = 0
                var brightness: CGFloat = 0
                var alpha: CGFloat = 0
                UIColor(red: red, green: green, blue: blue, alpha: 1)
                    .getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)

                guard saturation > 0.24, brightness > 0.08, brightness < 0.96 else { continue }
                let bucket = min(Int(hue * 24), 23)
                hueCounts[bucket] += 1
                hueSaturation[bucket] += saturation
                hueBrightness[bucket] += brightness
            }
        }

        guard let dominantBucket = hueCounts.indices.max(by: { hueCounts[$0] < hueCounts[$1] }),
              hueCounts[dominantBucket] > 0 else { return }

        let count = CGFloat(hueCounts[dominantBucket])
        let hue = (CGFloat(dominantBucket) + 0.5) / 24
        let saturation = min(hueSaturation[dominantBucket] / count, 0.88)
        let brightness = min((hueBrightness[dominantBucket] / count) * 0.48, 0.38)
        let garmentColor = UIColor(
            hue: hue,
            saturation: saturation,
            brightness: brightness,
            alpha: 1
        )
        backdropColor = Color(uiColor: garmentColor)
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

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(.black)
                    .frame(width: 46, height: 46)
                    .background(.white.opacity(0.48), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 1))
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
            Color.clear.frame(width: 46, height: 46)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 38)
    }
}

private struct ProductQuickViewCard: View {
    let product: StoreProduct
    let cardHeight: CGFloat
    let isFavourite: Bool
    let namespace: Namespace.ID
    let onViewDetails: () -> Void
    let onAddToBag: () -> Void
    let onToggleFavourite: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(.systemGray3))
                .frame(width: 58, height: 7)
                .padding(.top, 15)
                .padding(.bottom, 25)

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

            RemoteProductImage(url: product.imageURL, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .frame(height: cardHeight * 0.52)
                .background(Color(.secondarySystemBackground))
                .clipped()
                .matchedGeometryEffect(
                    id: "product-image-\\(product.id)",
                    in: namespace,
                    isSource: true
                )
                .accessibilityLabel(product.name)
                .accessibilityHint("Swipe up to view product details")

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
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 7))
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)

            HStack {
                Text("Color: Khaki")
                    .font(.system(size: 14))
                    .foregroundStyle(.primary)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 14)

            HStack(spacing: 12) {
                Button(action: onViewDetails) {
                    Text("View details")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.primary, lineWidth: 1.5))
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
        .frame(height: cardHeight, alignment: .top)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
        .shadow(color: .black.opacity(0.22), radius: 22, y: 12)
    }
}
