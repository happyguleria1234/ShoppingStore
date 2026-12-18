import SwiftUI

/// A horizontally paged product preview that can expand and collapse like an interactive sheet.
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
    @State private var isExpanded = false
    @State private var verticalDrag: CGFloat = 0
    @State private var isDismissing = false

    private let expandThreshold: CGFloat = 90
    private let collapseThreshold: CGFloat = 110
    private let dismissThreshold: CGFloat = 230

    var body: some View {
        GeometryReader { proxy in
            let expandedWidth = proxy.size.width
            let collapsedWidth = min(proxy.size.width - 64, 520)
            let cardWidth = isExpanded ? expandedWidth : collapsedWidth
            let collapsedHeight = proxy.size.height * 0.76
            let cardHeight = isExpanded ? proxy.size.height : collapsedHeight
            let topInset = isExpanded ? 0 : proxy.size.height * 0.105
            let headerHeight: CGFloat = isExpanded ? 0 : 84
            let dragScale = 1 - min(abs(verticalDrag) / max(proxy.size.height, 1), 1) * 0.025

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
                .opacity(isExpanded ? 0.96 : 1)

                VStack(spacing: 0) {
                    header
                        .frame(height: headerHeight)
                        .opacity(isExpanded ? 0 : 1)
                        .clipped()

                    ScrollView(.horizontal) {
                        LazyHStack(spacing: isExpanded ? 0 : 14) {
                            ForEach(products) { item in
                                ProductQuickViewCard(
                                    product: item,
                                    cardHeight: cardHeight,
                                    isFavourite: isFavourite(item),
                                    namespace: namespace,
                                    isExpanded: isExpanded,
                                    onViewDetails: { onViewDetails(item) },
                                    onToggleFavourite: { onToggleFavourite(item) }
                                )
                                .frame(width: cardWidth, height: cardHeight)
                                .id(item.id)
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.horizontal, isExpanded ? 0 : (proxy.size.width - collapsedWidth) / 2)
                    }
                    .frame(height: cardHeight)
                    .scrollDisabled(isExpanded)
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
                .padding(.top, topInset)
                .offset(y: verticalDrag)
                .scaleEffect(dragScale, anchor: .top)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
            .contentShape(Rectangle())
            .onAppear { activeProductID = product.id }
            .onChange(of: product.id) { _, newID in
                guard activeProductID != newID else { return }
                withAnimation(.snappy(duration: 0.3)) {
                    activeProductID = newID
                }
            }
            // A single vertical gesture controls the sheet. Horizontal paging remains
            // owned by the horizontal ScrollView.
            .simultaneousGesture(
                DragGesture(minimumDistance: 12, coordinateSpace: .local)
                    .onChanged { value in
                        guard !isDismissing else { return }
                        let dx = abs(value.translation.width)
                        let dy = value.translation.height
                        guard abs(dy) > dx * 1.15 else { return }

                        if isExpanded {
                            verticalDrag = max(0, dy)
                        } else {
                            // Upward movement expands; downward movement dismisses.
                            verticalDrag = dy
                        }
                    }
                    .onEnded { value in
                        guard !isDismissing else { return }
                        let dx = abs(value.translation.width)
                        let dy = value.translation.height
                        guard abs(dy) > dx * 1.15 else {
                            resetDrag()
                            return
                        }

                        if !isExpanded, dy < -expandThreshold {
                            withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                                isExpanded = true
                                verticalDrag = 0
                            }
                        } else if dy > 0 {
                            if dy > dismissThreshold ||
                                value.predictedEndTranslation.height > proxy.size.height * 0.42 {
                                dismissQuickView(screenHeight: proxy.size.height)
                            } else if isExpanded, dy > collapseThreshold {
                                withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                                    isExpanded = false
                                    verticalDrag = 0
                                }
                            } else {
                                resetDrag()
                            }
                        } else {
                            resetDrag()
                        }
                    }
            )
        }
        .ignoresSafeArea()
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
    let isExpanded: Bool
    let onViewDetails: () -> Void
    let onToggleFavourite: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(.systemGray3))
                .frame(width: 58, height: 7)
                .padding(.top, 15)
                .padding(.bottom, 25)
                .opacity(isExpanded ? 0 : 1)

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
            .padding(.top, isExpanded ? 62 : 0)
            .padding(.bottom, 18)

            Button(action: onViewDetails) {
                RemoteProductImage(url: product.imageURL, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(height: max(220, cardHeight - (isExpanded ? 145 : 125)))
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
        .clipShape(
            RoundedRectangle(
                cornerRadius: isExpanded ? 0 : 38,
                style: .continuous
            )
        )
        .shadow(color: .black.opacity(isExpanded ? 0 : 0.22), radius: 22, y: 12)
    }
}
