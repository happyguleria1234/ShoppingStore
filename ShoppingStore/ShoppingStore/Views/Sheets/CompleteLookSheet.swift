import SwiftUI

struct CompleteLookSheet: View {
    let products: [StoreProduct]
    let onAddToBag: (StoreProduct) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Complete the look")
                        .font(.system(size: 22, weight: .bold))
                    Text("Style this item with pieces selected for you.")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)

                    ForEach(products) { product in
                        HStack(spacing: 12) {
                            RemoteProductImage(url: product.imageURL)
                                .frame(width: 86, height: 112)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                            VStack(alignment: .leading, spacing: 6) {
                                Text(product.brand)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(product.name)
                                    .font(.system(size: 12))
                                    .lineLimit(2)
                                ProductPriceView(product: product, compact: true)
                            }
                            Spacer(minLength: 4)
                            Button { onAddToBag(product) } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.primary)
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().stroke(Color(.separator)))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Style it your way")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
