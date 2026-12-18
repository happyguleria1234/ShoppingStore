import SwiftUI

/// A compact, swipeable product preview that expands into the product detail page.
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
    @State private var dismissalDrag: CGFloat = 0
    @State private var isDismissing = false

    private let dismissalDistance: CGFloat = 130
    private let dismissalVelocityDistance: CGFloat = 260

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(proxy.size.width - 64, 520)
            // The preview begins around the lower third of the screen.
            // An upward swipe expands it into the full product detail view.
            let cardHeight = proxy.size.height * 0.76
            let dragProgress = min(dismissalDrag / max(proxy.size.height, 1), 1)

            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [
                        Color(red: 0.10, green: 0.075, blue: 0.075),
                        Color(red: 0.025, green: 0.035, blue: 0.065)
                    ],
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
                .padding(.top, proxy.size.height * 0.105)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            // Move and subtly scale the complete quick-view overlay with the finger.
            .offset(y: dismissalDrag)
            .scaleEffect(1 - (dragProgress * 0.035), anchor: .top)
            .onAppear { activeProductID = product.id }
            .onChange(of: product.id) { _, newID in
                guard activeProductID != newID else { return }
                withAnimation(.snappy(duration: 0.3)) {
                    activeProductID = newID
                }
            }
            // Simultaneous recognition lets the horizontal ScrollView keep paging.
            // Only a clearly downward, predominantly vertical drag affects dismissal.
            .simultaneousGesture(
                DragGesture(minimumDistance: 12, coordinateSpace: .local)
                    .onChanged { value in
                        guard !isDismissing else { return }
                        let dx = abs(value.translation.width)
                        let dy = value.translation.height
                        guard dy > 0, dy > dx * 1.15 else { return }
                        dismissalDrag = dy
                    }
                    .onEnded { value in
                        guard !isDismissing else { return }

                        let dx = abs(value.translation.width)
                        let dy = value.translation.height
                        let isVerticalDownwardSwipe = dy > 0 && dy > dx * 1.15
                        guard isVerticalDownwardSwipe else {
                            withAnimation(.interactiveSpring(response: 0.38, dampingFraction: 0.82)) {
                                dismissalDrag = 0
                            }
                            return
                        }

                        let predictedDistance = value.predictedEndTranslation.height
                        let shouldDismiss = dy > dismissalDistance ||
                            (predictedDistance > dismissalVelocityDistance &&
                             predictedDistance > abs(value.predictedEndTranslation.width) * 1.15)

                        if shouldDismiss {
                            isDismissing = true
                            withAnimation(
                                .spring(response: 0.42, dampingFraction: 0.88),
                                completionCriteria: .logicallyComplete
                            ) {
                                dismissalDrag = proxy.size.height
                            } completion: {
                                onClose()
                            }
                        } else {
                            withAnimation(.interactiveSpring(response: 0.38, dampingFraction: 0.82)) {
                                dismissalDrag = 0
                            }
                        }
                    }
            )
        }
        .ignoresSafeArea()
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

            Button(action: onViewDetails) {
                RemoteProductImage(url: product.imageURL, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(height: max(220, cardHeight - 125))
                    .background(Color(.systemBackground))
                    .clipped()
                    .matchedGeometryEffect(
                        id: "product-image-\(product.id)",
                        in: namespace,
                        isSource: true
                    )
            }
            .buttonStyle(.plain)
        }
        .frame(height: cardHeight, alignment: .top)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
        .shadow(color: .black.opacity(0.22), radius: 22, y: 12)
        // A vertical upward swipe expands this card into the detail screen.
        // Horizontal gestures are left to the carousel's paging scroll view.
        .simultaneousGesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    let dx = abs(value.translation.width)
                    let dy = value.translation.height
                    guard dy < -70, abs(dy) > dx * 1.25 else { return }
                    onViewDetails()
                }
        )
    }
}
