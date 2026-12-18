import SwiftUI

struct ProductPriceView: View {
    let product: StoreProduct
    let compact: Bool

    private var discountPercentage: Int? {
        guard let originalPrice = product.originalPrice, originalPrice > 0 else { return nil }
        return Int(((originalPrice - product.price) / originalPrice * 100).rounded())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 5) {
            HStack(spacing: 5) {
                Text(product.isOnOffer ? "Now $\(product.price, specifier: "%.2f")" : "$\(product.price, specifier: "%.2f")")
                    .font(.system(size: compact ? 12 : 20, weight: .semibold))
                    .foregroundStyle(product.isOnOffer ? StoreStyle.merlot : .primary)

                if let originalPrice = product.originalPrice {
                    Text("$\(originalPrice, specifier: "%.2f")")
                        .font(.system(size: compact ? 10 : 13))
                        .strikethrough()
                        .foregroundStyle(.secondary)
                }
            }

            if let discountPercentage {
                Text("(\(discountPercentage)% off)")
                    .font(.system(size: compact ? 10 : 12, weight: .medium))
                    .foregroundStyle(StoreStyle.merlot)
            }
        }
    }
}

struct RatingStarsView: View {
    let rating: Double
    let count: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { index in
                Image(systemName: index < Int(rating.rounded()) ? "star.fill" : "star")
                    .font(.system(size: 9))
            }
            Text("(\(count))")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .padding(.leading, 4)
        }
    }
}
