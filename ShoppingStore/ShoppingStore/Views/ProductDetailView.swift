import SwiftUI

private struct DetailScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct ProductDetailView: View {
    // MARK: - Inputs
    let product: StoreProduct
    let isFavourite: Bool
    let namespace: Namespace.ID
    @Binding var searchText: String
    let onClose: () -> Void
    let onSwipeDown: () -> Void
    let onAddToBag: (Int) -> Void
    let onAddRelatedToBag: (StoreProduct) -> Void
    let onToggleFavourite: () -> Void

    // MARK: - Local State

    @State private var selectedColor = 0
    @State private var selectedSize: String?
    @State private var quantity = 1
    @State private var galleryPage = 0
    @State private var showCompleteLook = false
    @State private var dismissalDrag: CGFloat = 0
    @State private var scrollContentOffset: CGFloat = 0

    // MARK: - Product Options

    private let sizes = ["XS", "S", "M", "L", "XL"]
    private let colorNames = ["Pink Floral", "Black", "Navy"]
    private let swatches: [Color] = [
        Color(red: 0.84, green: 0.27, blue: 0.48), .black,
        Color(red: 0.12, green: 0.19, blue: 0.34)
    ]

    // MARK: - Computed Properties

    private var relatedProducts: [StoreProduct] {
        StoreProduct.samples.filter { $0.id != product.id }.prefix(3).map { $0 }
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    navigationHeader
                    productHeading
                    gallery
                    priceAndRating
                    colorSelector
                    sizeSelector
                    quantitySelector
                    DetailDisclosureRow(title: "Product details", subtitle: "Description, fit and fabric")
                    DetailDisclosureRow(title: "Shipping & returns", subtitle: "Delivery options and return information")
                    DetailDisclosureRow(title: "Ratings & reviews", subtitle: "\(product.reviewCount) customer reviews")
                }
                .padding(.bottom, 20)
                .background {
                    GeometryReader { geometry in
                        Color.clear.preference(
                            key: DetailScrollOffsetKey.self,
                            value: geometry.frame(in: .named("detailScroll")).minY
                        )
                    }
                }
            }
            .coordinateSpace(name: "detailScroll")
            .onPreferenceChange(DetailScrollOffsetKey.self) { scrollContentOffset = $0 }
            bottomActionBar
        }
        .background(Color(.systemBackground))
        .ignoresSafeArea(edges: .bottom)
        // Pull the detail page down to return to the same Quick View card.
        // The page follows the finger and either dismisses or springs back.
        .offset(y: max(0, dismissalDrag))
        .simultaneousGesture(
            DragGesture(minimumDistance: 12)
                .onChanged { value in
                    // The detail page scrolls normally. Pull-to-close activates
                    // only when its content is already at the top.
                    guard scrollContentOffset >= -2,
                          value.translation.height > 0,
                          value.translation.height > abs(value.translation.width) * 1.15 else { return }
                    dismissalDrag = value.translation.height
                }
                .onEnded { value in
                    guard scrollContentOffset >= -2,
                          value.translation.height > 0,
                          value.translation.height > abs(value.translation.width) * 1.15 else {
                        withAnimation(.interactiveSpring(response: 0.38, dampingFraction: 0.82)) {
                            dismissalDrag = 0
                        }
                        return
                    }

                    let shouldDismiss = value.translation.height > 120 ||
                        value.predictedEndTranslation.height > 220
                    if shouldDismiss {
                        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                            dismissalDrag = UIScreen.main.bounds.height
                        } completion: {
                            dismissalDrag = 0
                            onSwipeDown()
                        }
                    } else {
                        withAnimation(.interactiveSpring(response: 0.38, dampingFraction: 0.82)) {
                            dismissalDrag = 0
                        }
                    }
                }
        )
        .sheet(isPresented: $showCompleteLook) {
            CompleteLookSheet(products: relatedProducts, onAddToBag: onAddRelatedToBag)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Header

    private var navigationHeader: some View {
        HStack(spacing: 15) {
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 18)).foregroundStyle(.primary)
            }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search", text: $searchText).foregroundStyle(.primary)
            }
            .font(.system(size: 14))
            .padding(.horizontal, 12)
            .frame(height: 38)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: Capsule())
            Image(systemName: "sparkles").foregroundStyle(StoreStyle.merlot)
            ShareLink(item: "\(product.brand) — \(product.name)") {
                Image(systemName: "square.and.arrow.up").foregroundStyle(.primary)
            }
            Button(action: onToggleFavourite) {
                Image(systemName: isFavourite ? "heart.fill" : "heart")
                    .foregroundStyle(isFavourite ? .red : .primary)
            }
        }
        .font(.system(size: 19))
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 16)
    }

    // MARK: - Product Information

    private var productHeading: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(product.brand).font(.system(size: 16, weight: .semibold))
            Text(product.name + (product.isMacysExclusive ? ", Macy's Exclusive" : ""))
                .font(.system(size: 14))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    // MARK: - Product Gallery

    private var gallery: some View {
        ZStack(alignment: .bottomLeading) {
            TabView(selection: $galleryPage) {
                ForEach(Array(product.galleryImageURLs.enumerated()), id: \.offset) { index, imageURL in
                    RemoteProductImage(url: imageURL)
                        .frame(maxWidth: .infinity)
                        .frame(height: 470)
                        .clipped()
                        .matchedGeometryEffect(
                            id: "product-image-\(product.id)",
                            in: namespace,
                            isSource: false
                        )
                        .tag(index)
                }
            }
            .tabViewStyle(
                .page(indexDisplayMode: product.galleryImageURLs.count > 1 ? .automatic : .never)
            )
            .frame(height: 470)

            Button { showCompleteLook = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "tshirt")
                    Text("Complete the look").font(.system(size: 13, weight: .semibold))
                    Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 7))
            }
            .padding(.leading, 14)
            .padding(.bottom, 12)

            if product.isTrending {
                VStack(spacing: 3) {
                    Text("Trending").font(.system(size: 11, weight: .bold))
                    Text("85 bought recently").font(.system(size: 10))
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 6))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Pricing and Options

    private var priceAndRating: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 5) {
                if product.isOnOffer {
                    Text("LIMITED-TIME SPECIAL")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(StoreStyle.merlot)
                }
                ProductPriceView(product: product, compact: false)
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "star")
                Text(product.rating, format: .number.precision(.fractionLength(1)))
            }
            .font(.system(size: 15, weight: .semibold))
            .padding(9)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 7))
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 22)
    }

    private var colorSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Color: \(colorNames[selectedColor])").font(.system(size: 14))
            HStack(spacing: 12) {
                ForEach(swatches.indices, id: \.self) { index in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { selectedColor = index }
                    } label: {
                        Circle()
                            .fill(swatches[index])
                            .frame(width: 42, height: 42)
                            .padding(3)
                            .overlay {
                                Circle()
                                    .stroke(
                                        selectedColor == index ? StoreStyle.merlot : Color(.separator),
                                        lineWidth: selectedColor == index ? 2 : 1
                                    )
                            }
                    }
                    .accessibilityLabel(colorNames[index])
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private var sizeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Size").font(.system(size: 14, weight: .semibold))
                Spacer()
                Button("Size guide") {}.font(.system(size: 12)).underline()
            }
            HStack(spacing: 8) {
                ForEach(sizes, id: \.self) { size in
                    Button {
                        selectedSize = size
                    } label: {
                        Text(size)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(selectedSize == size ? .white : .primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(
                                selectedSize == size ? StoreStyle.merlot : Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 5)
                            )
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 22)
    }

    private var quantitySelector: some View {
        HStack {
            Text("Quantity").font(.system(size: 14, weight: .semibold))
            Spacer()
            HStack(spacing: 18) {
                Button { quantity = max(1, quantity - 1) } label: { Image(systemName: "minus") }
                Text("\(quantity)").monospacedDigit()
                Button { quantity = min(10, quantity + 1) } label: { Image(systemName: "plus") }
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 14)
            .frame(height: 38)
            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(.separator)))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    // MARK: - Bottom Actions

    private var bottomActionBar: some View {
        HStack(spacing: 12) {
            Button(action: onToggleFavourite) {
                Image(systemName: isFavourite ? "heart.fill" : "heart")
                    .font(.system(size: 20))
                    .foregroundStyle(isFavourite ? .red : .primary)
                    .frame(width: 48, height: 48)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.separator)))
            }
            Button {
                guard selectedSize != nil else { return }
                onAddToBag(quantity)
            } label: {
                Text(selectedSize == nil ? "Select a size" : "Add to bag")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(StoreStyle.merlot, in: RoundedRectangle(cornerRadius: 6))
            }
            .disabled(selectedSize == nil)
            .opacity(selectedSize == nil ? 0.75 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(.ultraThinMaterial)
    }
}
