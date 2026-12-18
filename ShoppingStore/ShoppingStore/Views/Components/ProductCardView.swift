import SwiftUI

struct ProductCardView: View {
    let product: StoreProduct
    let isFavourite: Bool
    let bagCount: Int
    let namespace: Namespace.ID
    let isImageTransitionSource: Bool
    let onTap: () -> Void
    let onAddToBag: () -> Void
    let onToggleFavourite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ZStack(alignment: .topTrailing) {
                Button(action: onTap) {
                    RemoteProductImage(url: product.imageURL)
                        .frame(maxWidth: .infinity).frame(height: 205).clipped()
                        .matchedGeometryEffect(id: "product-image-\(product.id)", in: namespace, isSource: isImageTransitionSource)
                }.buttonStyle(.plain)
                Button(action: onTap) {
                    Image(systemName: bagCount > 0 ? "checkmark" : "plus")
                        .font(.system(size: 14, weight: .medium)).foregroundStyle(.primary)
                        .frame(width: 34, height: 34).background(.white.opacity(0.95), in: Circle())
                }.padding(8)
            }
            Text(product.brand).font(.system(size: 11, weight: .semibold)).lineLimit(1)
            Text(product.name).font(.system(size: 11)).lineLimit(2).frame(height: 29, alignment: .topLeading)
            ProductPriceView(product: product, compact: true)
            HStack {
                RatingStarsView(rating: product.rating, count: product.reviewCount)
                Spacer()
                Button(action: onToggleFavourite) {
                    Image(systemName: isFavourite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavourite ? .red : .primary)
                }
            }.font(.system(size: 13))
        }
    }
}
