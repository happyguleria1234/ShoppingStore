import SwiftUI

/// Horizontal, peekable product carousel presented over the dimmed catalogue.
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
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [Color(red: 0.13, green: 0.09, blue: 0.08), Color(red: 0.035, green: 0.055, blue: 0.10)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                    carousel(width: geometry.size.width - 58)
                }
                .padding(.top, 8)
            }
            .onAppear { activeProductID = product.id }
        }
    }

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.28), in: Circle())
            }
            Spacer()
            VStack(spacing: 3) {
                Text("Women's Dresses")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Text("\(products.count) items")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            Color.clear.frame(width: 42, height: 42)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 28)
    }

    private func carousel(width: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 12) {
                ForEach(products) { item in
                    ProductQuickViewCard(
                        product: item,
                        isFavourite: isFavourite(item),
                        namespace: namespace,
                        onViewDetails: { onViewDetails(item) },
                        onToggleFavourite: { onToggleFavourite(item) }
                    )
                    .containerRelativeFrame(.horizontal, count: 1, spacing: 0)
                    .frame(width: width)
                    .id(item.id)
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, 29)
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $activeProductID)
        .onChange(of: activeProductID) { _, newID in
            guard let newID,
                  let newProduct = products.first(where: { $0.id == newID }) else { return }
            onSelectProduct(newProduct)
        }
    }
}

private struct ProductQuickViewCard: View {
    let product: StoreProduct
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
                .padding(.bottom, 10)

            HStack(spacing: 10) {
                Text(product.name)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 2)
                ShareLink(item: "\(product.brand) — \(product.name)") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(.primary)
                }
                Button(action: onToggleFavourite) {
                    Image(systemName: isFavourite ? "heart.fill" : "heart")
                        .font(.system(size: 21, weight: .medium))
                        .foregroundStyle(isFavourite ? .red : .primary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Button(action: onViewDetails) {
                RemoteProductImage(url: product.imageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 540)
                    .clipped()
                    .matchedGeometryEffect(
                        id: "product-image-\(product.id)",
                        in: namespace,
                        isSource: false
                    )
            }
            .buttonStyle(.plain)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [.clear, .black.opacity(0.04)], startPoint: .top, endPoint: .bottom)
                .frame(height: 18)
                .allowsHitTesting(false)
        }
    }
}
