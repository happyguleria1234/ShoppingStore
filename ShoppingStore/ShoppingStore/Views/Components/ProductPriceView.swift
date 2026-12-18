import SwiftUI

struct ProductPriceView: View {
    let product: StoreProduct
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 5) {
            HStack(spacing: 5) {
                Text(product.isOnOffer ? "Now $\(product.price, specifier: "%.2f")" : "$\(product.price, specifier: "%.2f")")
                    .font(.system(size: compact ? 12 : 20, weight: .semibold))
                    .foregroundStyle(product.isOnOffer ? StoreStyle.merlot : .primary)
                if let oldPrice = product.originalPrice {
                    Text("$\(oldPrice, specifier: "%.2f")").font(.system(size: compact ? 10 : 13))
                        .strikethrough().foregroundStyle(.secondary)
                }
            }
            if product.isOnOffer {
                Text("(25% off)").font(.system(size: compact ? 10 : 12, weight: .medium))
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
                Image(systemName: index < Int(rating.rounded()) ? "star.fill" : "star").font(.system(size: 9))
            }
            Text("(\(count))").font(.system(size: 9)).foregroundStyle(.secondary).padding(.leading, 4)
        }
    }
}
