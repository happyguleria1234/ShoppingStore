import SwiftUI

struct ProductCardView: View {
    // MARK: - Properties

    let product: StoreProduct
    let isFavourite: Bool
    let bagCount: Int
    let namespace: Namespace.ID
    let isImageTransitionSource: Bool
    let onTap: () -> Void
    let onAddToBag: () -> Void
    let onToggleFavourite: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: StoreStyle.spacingSmall) {
            productImage

            productInformation

            ProductPriceView(product: product, compact: true)

            productActions
        }
    }

    // MARK: - Subviews

    private var productImage: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onTap) {
                RemoteProductImage(url: product.imageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: StoreStyle.productCardImageHeight)
                    .clipped()
                    .matchedGeometryEffect(
                        id: "product-image-\(product.id)",
                        in: namespace,
                        isSource: isImageTransitionSource
                    )
            }
            .buttonStyle(.plain)

            Button(action: onAddToBag) {
                Image(systemName: bagCount > 0 ? "checkmark" : "plus")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.primary)
                    .frame(width: StoreStyle.actionButtonSize, height: StoreStyle.actionButtonSize)
                    .background(.white.opacity(0.95), in: Circle())
            }
            .padding(8)
        }
    }

    private var productInformation: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(product.brand)
                .font(.system(size: 11, weight: .semibold))
                .lineLimit(1)

            Text(product.name)
                .font(.system(size: 11))
                .lineLimit(2)
                .frame(height: 29, alignment: .topLeading)
        }
    }

    private var productActions: some View {
        HStack {
            RatingStarsView(rating: product.rating, count: product.reviewCount)

            Spacer()

            Button(action: onToggleFavourite) {
                Image(systemName: isFavourite ? "heart.fill" : "heart")
                    .foregroundStyle(isFavourite ? .red : .primary)
            }
            .accessibilityLabel(isFavourite ? "Remove from favourites" : "Add to favourites")
        }
        .font(.system(size: 13))
    }
}
