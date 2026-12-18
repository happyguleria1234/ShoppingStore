import SwiftUI

/// Full-screen quick-view overlay with a horizontally paging product carousel.
struct ProductQuickView: View {
    let products: [StoreProduct]
    let product: StoreProduct
    let isFavourite: (StoreProduct) -> Bool
    let namespace: Namespace.ID
    let onClose: () -> Void
    let onSelectProduct: (StoreProduct) -> Void
    let onViewDetails: (StoreProduct) -> Void
    let onToggleFavourite: (StoreProduct) -> Void

    @State private var activeProductID: Int?

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(proxy.size.width - 40, 520)
            let cardHeight = max(420, proxy.size.height - 150)

            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.10, green: 0.075, blue: 0.075), Color(red: 0.025, green: 0.035, blue: 0.065)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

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
                    .onChange(of: activeProductID) { _, newID in
                        guard let newID,
                              let selected = products.first(where: { $0.id == newID }) else { return }
                        onSelectProduct(selected)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, 6)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear { activeProductID = product.id }
            .onChange(of: product.id) { _, newID in
                guard activeProductID != newID else { return }
                withAnimation(.snappy(duration: 0.3)) {
                    activeProductID = newID
                }
            }
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.18), in: Circle())
            }
            Spacer()
            VStack(spacing: 3) {
                Text("Women's Dresses")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Text("\(products.count) items")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.72))
            }
            Spacer()
            Color.clear.frame(width: 42, height: 42)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 18)
    }
}

private struct ProductQuickViewCard: View {
    let product: StoreProduct
    let cardHeight: CGFloat
    let isFavourite: Bool
    let namespace: Namespace.ID
    let onViewDetails: () -> Void
    let onToggleFavourite: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(.systemGray3))
                .frame(width: 38, height: 5)
                .padding(.top, 9)
                .padding(.bottom, 8)

            HStack(spacing: 10) {
                Text(product.name)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 2)
                ShareLink(item: "\(product.brand) — \(product.name)") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.primary)
                }
                Button(action: onToggleFavourite) {
                    Image(systemName: isFavourite ? "heart.fill" : "heart")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(isFavourite ? .red : .primary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            Button(action: onViewDetails) {
                RemoteProductImage(url: product.imageURL, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(height: cardHeight - 78)
                    .background(Color(.systemBackground))
                    .clipped()
                    .matchedGeometryEffect(
                        id: "product-image-\(product.id)",
                        in: namespace,
                        isSource: false
                    )
            }
            .buttonStyle(.plain)
        }
        .frame(height: cardHeight, alignment: .top)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.22), radius: 22, y: 12)
    }
}
