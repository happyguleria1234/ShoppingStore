import SwiftUI

struct ProductQuickView: View {
    let product: StoreProduct
    let isFavourite: Bool
    let namespace: Namespace.ID
    let onClose: () -> Void
    let onViewDetails: () -> Void
    let onAddToBag: () -> Void
    let onToggleFavourite: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0.035, green: 0.055, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                VStack(spacing: 0) {
                    Capsule().fill(Color.secondary.opacity(0.45))
                        .frame(width: 38, height: 5).padding(.top, 9).padding(.bottom, 10)
                    HStack(spacing: 14) {
                        Text(product.name).font(.system(size: 14, weight: .medium)).lineLimit(1)
                        Spacer()
                        ShareLink(item: "\(product.brand) — \(product.name)") {
                            Image(systemName: "square.and.arrow.up").font(.system(size: 19)).foregroundStyle(.primary)
                        }
                        Button(action: onToggleFavourite) {
                            Image(systemName: isFavourite ? "heart.fill" : "heart")
                                .font(.system(size: 21)).foregroundStyle(isFavourite ? .red : .primary)
                        }
                    }
                    .padding(.horizontal, 17).padding(.vertical, 12)

                    ScrollView(showsIndicators: false) {
                        Button(action: onViewDetails) {
                            RemoteProductImage(url: product.imageURL)
                                .frame(maxWidth: .infinity).frame(height: 520).clipped()
                                .matchedGeometryEffect(id: "product-image-\(product.id)", in: namespace, isSource: false)
                        }.buttonStyle(.plain)

                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.brand).font(.system(size: 12, weight: .semibold))
                                ProductPriceView(product: product, compact: false)
                            }
                            Spacer()
                            Button("View details", action: onViewDetails)
                                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.primary)
                                .padding(.horizontal, 14).frame(height: 42)
                                .overlay(RoundedRectangle(cornerRadius: 5).stroke(.primary))
                            Button(action: onAddToBag) {
                                Text("Add to bag").font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.white).padding(.horizontal, 14).frame(height: 42)
                                    .background(StoreStyle.merlot, in: RoundedRectangle(cornerRadius: 5))
                            }
                        }.padding(16)
                    }
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }

    private var header: some View {
        HStack {
            Spacer()
            VStack(spacing: 4) {
                Text(product.category).font(.system(size: 17, weight: .medium))
                Text("Explore products").font(.system(size: 13)).foregroundStyle(.white.opacity(0.8))
            }.foregroundStyle(.white)
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark").foregroundStyle(.white)
                    .frame(width: 42, height: 42).background(.white.opacity(0.22), in: Circle())
            }
        }
        .padding(.horizontal, 22).padding(.top, 12).padding(.bottom, 42)
    }
}
