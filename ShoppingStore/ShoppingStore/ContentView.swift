import SwiftUI

// MARK: - Product model
struct StoreProduct: Identifiable, Hashable {
    let id: Int
    let brand, name: String
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCount: Int
    let imageURL: String
    let category: String
    var isOnOffer: Bool { originalPrice != nil }

    static let samples: [StoreProduct] = [
        .init(id: 1, brand: "Lauren Ralph Lauren", name: "Women's Twist-Front Collared Shirt Dress", price: 165, originalPrice: nil, rating: 4.5, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=1200", category: "Women's Clothing"),
        .init(id: 2, brand: "Karl Lagerfeld Paris", name: "Women's Vertical Striped Piping Midi Dress", price: 141.75, originalPrice: 189, rating: 4.4, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1539008835657-9e8e9680c956?w=1200", category: "Women's Clothing"),
        .init(id: 3, brand: "I.N.C. International Concepts", name: "Women's Sleeveless V-Neck Linen-Blend Midi Dress", price: 100.88, originalPrice: 134.50, rating: 4.3, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=1200", category: "Women's Clothing"),
        .init(id: 4, brand: "Julia Jordan", name: "Women's Short-Sleeve V-Neck Eyelet Midi Shirt Dress", price: 104.25, originalPrice: 139, rating: 4.2, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=1200", category: "Women's Clothing"),
        .init(id: 5, brand: "Lauren Ralph Lauren", name: "Women's Linen Shirt Dress", price: 195, originalPrice: nil, rating: 4.6, reviewCount: 42, imageURL: "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=1200", category: "Petite Clothing"),
        .init(id: 6, brand: "Style & Co", name: "Women's Floral Summer Dress", price: 79.50, originalPrice: 99, rating: 4.1, reviewCount: 28, imageURL: "https://images.unsplash.com/photo-1585487000160-6ebcfceleb?w=1200", category: "Plus Size Clothing")
    ]
}

// MARK: - Store
struct ShoppingStoreView: View {
    @State private var search = ""
    @State private var category = "Women's Clothing"
    @State private var filter: String?
    @State private var tab = "Home"
    @State private var selected: StoreProduct?
    @State private var quickView = false
    @State private var detailView = false
    @State private var favourites: Set<Int> = []
    @State private var bag: [Int: Int] = [:]
    @State private var showFilters = false
    @State private var showAssistant = false
    @Namespace private var imageTransition

    private let categories = ["Women's Clothing", "Plus Size Clothing", "Petite Clothing", "Dresses", "Shoes"]
    private let filters = ["Filters", "Offers", "Brand", "Price", "Delivery"]
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var visibleProducts: [StoreProduct] {
        StoreProduct.samples.filter { p in
            let matchesText = search.isEmpty || p.name.localizedCaseInsensitiveContains(search) || p.brand.localizedCaseInsensitiveContains(search)
            let matchesCategory = category == "Women's Clothing" || p.category == category || category == "Dresses"
            return matchesText && matchesCategory && (filter != "Offers" || p.isOnOffer)
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                categoryPicker
                filterPicker
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 22) {
                        ForEach(visibleProducts) { product in
                            ProductCard(
                                product: product,
                                favourite: favourites.contains(product.id),
                                bagCount: bag[product.id] ?? 0,
                                image: { productImage(product, height: 205, source: !(quickView || detailView)) },
                                onTap: { open(product) },
                                onAdd: { add(product) },
                                onFavourite: { toggleFavourite(product) }
                            )
                        }
                    }
                    .padding(.horizontal, 12).padding(.top, 14).padding(.bottom, 24)
                }
                StoreTabBar(selection: $tab, bagCount: bag.values.reduce(0, +))
            }
            .allowsHitTesting(!quickView && !detailView)
            .accessibilityHidden(quickView || detailView)

            if quickView, let product = selected {
                ProductQuickView(
                    product: product,
                    favourite: favourites.contains(product.id),
                    image: { productImage(product, height: 520, source: true) },
                    onClose: closeProduct,
                    onDetails: showDetails,
                    onAdd: { add(product) },
                    onFavourite: { toggleFavourite(product) }
                )
                .zIndex(2)
                .transition(.opacity)
            }

            if detailView, let product = selected {
                ProductDetailView(
                    product: product,
                    favourite: favourites.contains(product.id),
                    bagCount: bag[product.id] ?? 0,
                    selection: $tab,
                    image: { productImage(product, height: 500, source: true) },
                    onClose: closeProduct,
                    onAdd: { add(product) },
                    onFavourite: { toggleFavourite(product) }
                )
                .zIndex(3)
                .transition(.opacity)
            }
        }
        .background(Color(.systemBackground))
        .sheet(isPresented: $showFilters) { FilterSheet().presentationDetents([.medium]) }
        .sheet(isPresented: $showAssistant) { AssistantSheet().presentationDetents([.medium, .large]) }
        .animation(.spring(response: 0.5, dampingFraction: 0.86), value: quickView)
        .animation(.spring(response: 0.52, dampingFraction: 0.88), value: detailView)
    }

    @ViewBuilder
    private func productImage(_ product: StoreProduct, height: CGFloat, source: Bool) -> some View {
        RemoteProductImage(url: product.imageURL)
            .frame(maxWidth: .infinity).frame(height: height).clipped()
            .matchedGeometryEffect(id: "product-image-\(product.id)", in: imageTransition, isSource: source)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Button {} label: { Image(systemName: "chevron.left").foregroundStyle(.primary) }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search", text: $search).font(.system(size: 14))
                Image(systemName: "barcode.viewfinder")
            }
            .padding(.horizontal, 11).frame(height: 38)
            .background(Color(.secondarySystemBackground), in: Capsule())
            Button { showAssistant = true } label: {
                Text("Ask Macy's+").font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary).padding(.horizontal, 10).padding(.vertical, 9)
                    .overlay(Capsule().stroke(Color.pink, lineWidth: 1.5))
            }
        }
        .padding(.horizontal, 14).padding(.top, 8).padding(.bottom, 12)
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { item in
                    Button { category = item } label: {
                        Text(item).font(.system(size: 12, weight: category == item ? .semibold : .regular))
                            .foregroundStyle(.primary).padding(.horizontal, 12).padding(.vertical, 9)
                            .background(category == item ? Color(.tertiarySystemFill) : .clear, in: Capsule())
                            .overlay(Capsule().stroke(Color(.separator), lineWidth: 0.7))
                    }
                }
            }.padding(.horizontal, 12)
        }.padding(.bottom, 12)
    }

    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { item in
                    Button {
                        if item == "Filters" { showFilters = true }
                        else { filter = filter == item ? nil : item }
                    } label: {
                        HStack(spacing: 5) {
                            if item == "Filters" { Image(systemName: "slider.horizontal.3") }
                            Text(item)
                            if ["Brand", "Price", "Delivery"].contains(item) { Image(systemName: "chevron.down").font(.system(size: 9)) }
                        }
                        .font(.system(size: 12, weight: .medium)).foregroundStyle(.primary)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(filter == item ? Color(.tertiarySystemFill) : .clear)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.separator), lineWidth: 0.8))
                    }
                }
            }.padding(.horizontal, 12)
        }.padding(.bottom, 2)
    }

    private func open(_ product: StoreProduct) {
        selected = product
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) { quickView = true }
    }

    private func showDetails() {
        withAnimation(.spring(response: 0.52, dampingFraction: 0.88)) {
            quickView = false
            detailView = true
        }
    }

    private func closeProduct() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.88)) {
            quickView = false
            detailView = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { selected = nil }
    }

    private func add(_ product: StoreProduct) { bag[product.id, default: 0] += 1 }
    private func toggleFavourite(_ product: StoreProduct) {
        if favourites.contains(product.id) { favourites.remove(product.id) }
        else { favourites.insert(product.id) }
    }
}

// MARK: - Product card
struct ProductCard<ImageContent: View>: View {
    let product: StoreProduct
    let favourite: Bool
    let bagCount: Int
    @ViewBuilder let image: () -> ImageContent
    let onTap, onAdd, onFavourite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ZStack(alignment: .topTrailing) {
                Button(action: onTap) { image() }.buttonStyle(.plain)
                Button(action: onAdd) {
                    Image(systemName: bagCount > 0 ? "checkmark" : "plus")
                        .font(.system(size: 14, weight: .medium)).foregroundStyle(.primary)
                        .frame(width: 34, height: 34).background(.white.opacity(0.95), in: Circle())
                }.padding(8)
            }
            Text(product.brand).font(.system(size: 11, weight: .semibold)).lineLimit(1)
            Text(product.name).font(.system(size: 11)).lineLimit(2).frame(height: 29, alignment: .topLeading)
            ProductPrice(product: product, compact: true)
            HStack {
                RatingStars(rating: product.rating, count: product.reviewCount)
                Spacer()
                Button(action: onFavourite) {
                    Image(systemName: favourite ? "heart.fill" : "heart").foregroundStyle(favourite ? .red : .primary)
                }
            }.font(.system(size: 13))
        }
        .contentShape(Rectangle()).onTapGesture(perform: onTap)
    }
}

// MARK: - Quick view stage (dark backdrop + expanding image)
struct ProductQuickView<ImageContent: View>: View {
    let product: StoreProduct
    let favourite: Bool
    @ViewBuilder let image: () -> ImageContent
    let onClose, onDetails, onAdd, onFavourite: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0.035, green: 0.055, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Text("Women's Dresses").font(.system(size: 17, weight: .medium))
                        Text("6 items").font(.system(size: 13)).foregroundStyle(.white.opacity(0.8))
                    }.foregroundStyle(.white)
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark").foregroundStyle(.white)
                            .frame(width: 42, height: 42).background(.white.opacity(0.22), in: Circle())
                    }
                }.padding(.horizontal, 22).padding(.top, 12).padding(.bottom, 42)

                VStack(spacing: 0) {
                    Capsule().fill(Color.secondary.opacity(0.45)).frame(width: 38, height: 5).padding(.top, 9).padding(.bottom, 10)
                    HStack(spacing: 14) {
                        Text(product.name).font(.system(size: 14, weight: .medium)).lineLimit(1)
                        Spacer()
                        ShareLink(item: "\(product.brand) — \(product.name)") {
                            Image(systemName: "square.and.arrow.up").font(.system(size: 19)).foregroundStyle(.primary)
                        }
                        Button(action: onFavourite) {
                            Image(systemName: favourite ? "heart.fill" : "heart")
                                .font(.system(size: 21)).foregroundStyle(favourite ? .red : .primary)
                        }
                    }.padding(.horizontal, 17).padding(.vertical, 12)

                    ScrollView(showsIndicators: false) {
                        Button(action: onDetails) { image() }.buttonStyle(.plain)
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.brand).font(.system(size: 12, weight: .semibold))
                                ProductPrice(product: product, compact: false)
                            }
                            Spacer()
                            Button("View details", action: onDetails)
                                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.primary)
                                .padding(.horizontal, 14).frame(height: 42)
                                .overlay(RoundedRectangle(cornerRadius: 5).stroke(.primary))
                            Button(action: onAdd) {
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
}

// MARK: - Full product page
struct ProductDetailView<ImageContent: View>: View {
    let product: StoreProduct
    let favourite: Bool
    let bagCount: Int
    @Binding var selection: String
    @ViewBuilder let image: () -> ImageContent
    let onClose, onAdd, onFavourite: () -> Void
    @State private var selectedColor = 0
    @State private var selectedSize: String?
    @State private var quantity = 1
    @State private var page = 0
    @State private var showCompleteLook = false
    private let sizes = ["XS", "S", "M", "L", "XL"]
    private let colorNames = ["Pink Floral", "Black", "Navy"]
    private let swatches: [Color] = [Color(red: 0.84, green: 0.27, blue: 0.48), .black, Color(red: 0.12, green: 0.19, blue: 0.34)]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    VStack(alignment: .leading, spacing: 5) {
                        Text(product.brand).font(.system(size: 16, weight: .semibold))
                        Text(product.name).font(.system(size: 15))
                    }.padding(.horizontal, 20).padding(.bottom, 15)
                    gallery
                    HStack(alignment: .center) {
                        ProductPrice(product: product, compact: false)
                        Spacer()
                        HStack(spacing: 6) {
                            Image(systemName: "star")
                            Text(product.rating, format: .number.precision(.fractionLength(1)))
                        }.font(.system(size: 16, weight: .medium)).padding(9).background(Color(.secondarySystemBackground))
                    }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 22)
                    colorPicker
                    sizePicker
                    quantityPicker
                    DetailRow(title: "Product details", subtitle: "Description, fit and fabric")
                    DetailRow(title: "Shipping & returns", subtitle: "Delivery options and return information")
                    DetailRow(title: "Ratings & reviews", subtitle: "\(product.reviewCount) customer reviews")
                }.padding(.bottom, 20)
            }
            StoreTabBar(selection: $selection, bagCount: bagCount)
            bottomBar
        }
        .background(Color(.systemBackground))
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showCompleteLook) {
            CompleteLookSheet().presentationDetents([.medium, .large])
        }
    }

    private var header: some View {
        HStack(spacing: 15) {
            Button(action: onClose) { Image(systemName: "xmark").font(.system(size: 18)).foregroundStyle(.primary) }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                Text("Search").foregroundStyle(.secondary)
            }.font(.system(size: 14)).padding(.horizontal, 12).frame(height: 38)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground), in: Capsule())
            Image(systemName: "sparkles").foregroundStyle(StoreStyle.merlot)
            ShareLink(item: "\(product.brand) — \(product.name)") {
                Image(systemName: "square.and.arrow.up").foregroundStyle(.primary)
            }
            Button(action: onFavourite) {
                Image(systemName: favourite ? "heart.fill" : "heart").foregroundStyle(favourite ? .red : .primary)
            }
        }.font(.system(size: 19)).padding(.horizontal, 18).padding(.top, 10).padding(.bottom, 16)
    }

    private var gallery: some View {
        ZStack(alignment: .bottomLeading) {
            TabView(selection: $page) {
                image().frame(maxWidth: .infinity).frame(height: 470).clipped().tag(0)
                RemoteProductImage(url: product.imageURL).frame(height: 470).tag(1)
                RemoteProductImage(url: StoreProduct.samples[(product.id) % StoreProduct.samples.count].imageURL)
                    .frame(height: 470).tag(2)
            }.tabViewStyle(.page(indexDisplayMode: .automatic)).frame(height: 470)
            Button { showCompleteLook = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "tshirt")
                    Text("Complete the look").font(.system(size: 13, weight: .semibold))
                    Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.primary).padding(.horizontal, 12).padding(.vertical, 10)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 7))
            }.padding(.leading, 14).padding(.bottom, 12)
        }
    }

    private var colorPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Color: \(colorNames[selectedColor])").font(.system(size: 14))
            HStack(spacing: 12) {
                ForEach(swatches.indices, id: \.self) { index in
                    Button { withAnimation(.easeInOut(duration: 0.2)) { selectedColor = index } } label: {
                        Circle().fill(swatches[index]).frame(width: 42, height: 42).padding(3)
                            .overlay(Circle().stroke(selectedColor == index ? StoreStyle.merlot : Color(.separator), lineWidth: selectedColor == index ? 2 : 1))
                    }.accessibilityLabel(colorNames[index])
                }
            }
        }.padding(.horizontal, 20).padding(.bottom, 24)
    }

    private var sizePicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Size").font(.system(size: 14, weight: .semibold))
                Spacer()
                Button("Size guide") {}.font(.system(size: 12)).underline()
            }
            HStack(spacing: 8) {
                ForEach(sizes, id: \.self) { size in
                    Button { selectedSize = size } label: {
                        Text(size).font(.system(size: 13, weight: .medium))
                            .foregroundStyle(selectedSize == size ? .white : .primary)
                            .frame(maxWidth: .infinity).frame(height: 42)
                            .background(selectedSize == size ? StoreStyle.merlot : Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 5))
                    }
                }
            }
        }.padding(.horizontal, 20).padding(.bottom, 22)
    }

    private var quantityPicker: some View {
        HStack {
            Text("Quantity").font(.system(size: 14, weight: .semibold))
            Spacer()
            HStack(spacing: 18) {
                Button { quantity = max(1, quantity - 1) } label: { Image(systemName: "minus") }
                Text("\(quantity)").monospacedDigit()
                Button { quantity = min(10, quantity + 1) } label: { Image(systemName: "plus") }
            }.foregroundStyle(.primary).padding(.horizontal, 14).frame(height: 38)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(.separator)))
        }.padding(.horizontal, 20).padding(.bottom, 24)
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button(action: onFavourite) {
                Image(systemName: favourite ? "heart.fill" : "heart").font(.system(size: 20))
                    .foregroundStyle(favourite ? .red : .primary).frame(width: 48, height: 48)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.separator)))
            }
            Button {
                guard selectedSize != nil else { return }
                for _ in 0..<quantity { onAdd() }
            } label: {
                Text(selectedSize == nil ? "Select a size" : "Add to bag")
                    .font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(StoreStyle.merlot, in: RoundedRectangle(cornerRadius: 6))
            }.disabled(selectedSize == nil).opacity(selectedSize == nil ? 0.75 : 1)
        }.padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 28).background(.ultraThinMaterial)
    }
}

// MARK: - Reusable components
struct StoreTabBar: View {
    @Binding var selection: String
    let bagCount: Int
    private let tabs = [("Home", "house"), ("Shop", "magnifyingglass"), ("For you", "star"), ("Bag", "bag"), ("Jane", "person")]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.0) { item in
                Button { selection = item.0 } label: {
                    VStack(spacing: 5) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: item.1).font(.system(size: 19, weight: selection == item.0 ? .semibold : .regular))
                            if item.0 == "For you" { Circle().fill(.red).frame(width: 5, height: 5).offset(x: 3, y: -2) }
                            if item.0 == "Bag" && bagCount > 0 {
                                Text("\(bagCount)").font(.system(size: 8, weight: .bold)).foregroundStyle(.white)
                                    .padding(3).background(.red, in: Circle()).offset(x: 9, y: -7)
                            }
                        }
                        Text(item.0).font(.system(size: 10, weight: selection == item.0 ? .semibold : .regular))
                    }.foregroundStyle(selection == item.0 ? StoreStyle.merlot : Color.primary)
                        .frame(maxWidth: .infinity).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
        }
        .padding(.top, 11).padding(.bottom, 7).background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(Color(.separator).opacity(0.5)).frame(height: 0.5) }
    }
}

struct ProductPrice: View {
    let product: StoreProduct
    let compact: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 5) {
            HStack(spacing: 5) {
                Text(product.isOnOffer ? "Now $\(product.price, specifier: "%.2f")" : "$\(product.price, specifier: "%.2f")")
                    .font(.system(size: compact ? 12 : 20, weight: .semibold))
                    .foregroundStyle(product.isOnOffer ? StoreStyle.merlot : .primary)
                if let old = product.originalPrice {
                    Text("$\(old, specifier: "%.2f")").font(.system(size: compact ? 10 : 13)).strikethrough().foregroundStyle(.secondary)
                }
            }
            if product.isOnOffer { Text("(25% off)").font(.system(size: compact ? 10 : 12, weight: .medium)).foregroundStyle(StoreStyle.merlot) }
        }
    }
}

struct RatingStars: View {
    let rating: Double
    let count: Int
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { i in Image(systemName: i < Int(rating.rounded()) ? "star.fill" : "star").font(.system(size: 9)) }
            Text("(\(count))").font(.system(size: 9)).foregroundStyle(.secondary).padding(.leading, 4)
        }
    }
}

struct DetailRow: View {
    let title, subtitle: String
    @State private var expanded = false
    var body: some View {
        VStack(spacing: 0) {
            Button { withAnimation(.easeInOut(duration: 0.22)) { expanded.toggle() } } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.primary)
                        Text(subtitle).font(.system(size: 12)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: expanded ? "minus" : "plus").font(.system(size: 13))
                }.padding(.horizontal, 20).padding(.vertical, 15).contentShape(Rectangle())
            }.buttonStyle(.plain)
            if expanded {
                Text("Product information will appear here when the product API is connected.")
                    .font(.system(size: 12)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20).padding(.bottom, 15)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            Divider().padding(.leading, 20)
        }
    }
}

struct CompleteLookSheet: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("Complete the look").font(.system(size: 22, weight: .bold))
                Text("Pieces selected to pair with this item.").font(.system(size: 14)).foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    Image(systemName: "handbag").font(.system(size: 30)).frame(width: 76, height: 90).background(Color(.secondarySystemBackground))
                    VStack(alignment: .leading) {
                        Text("Accessories edit").font(.system(size: 14, weight: .semibold))
                        Text("Suggested styling pieces").font(.system(size: 12)).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Spacer()
            }.padding(20).navigationTitle("Style it your way").navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct FilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var offers = false
    @State private var sort = "Recommended"
    var body: some View {
        NavigationStack {
            Form {
                Section("Deals") { Toggle("On sale", isOn: $offers) }
                Section("Sort by") {
                    Picker("Sort", selection: $sort) {
                        Text("Recommended").tag("Recommended")
                        Text("Price: low to high").tag("Price: low to high")
                        Text("Price: high to low").tag("Price: high to low")
                        Text("Top rated").tag("Top rated")
                    }
                }
            }.navigationTitle("Filters")
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

struct AssistantSheet: View {
    @State private var question = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ask Macy's+").font(.system(size: 22, weight: .bold))
            Text("Your shopping assistant").font(.system(size: 14)).foregroundStyle(.secondary)
            Text("Ask for outfit ideas, size guidance or product recommendations.").font(.system(size: 14))
            Spacer()
            HStack {
                TextField("Ask a shopping question...", text: $question).textFieldStyle(.roundedBorder)
                Button { question = "" } label: { Image(systemName: "arrow.up.circle.fill").font(.system(size: 28)).foregroundStyle(.red) }
            }
        }.padding(22)
    }
}

struct RemoteProductImage: View {
    let url: String
    var body: some View {
        AsyncImage(url: URL(string: url)) { phase in
            switch phase {
            case .success(let image): image.resizable().scaledToFill()
            case .failure: placeholder
            case .empty: ZStack { Color(.secondarySystemBackground); ProgressView() }
            @unknown default: placeholder
            }
        }.background(Color(.secondarySystemBackground)).accessibilityHidden(true)
    }
    private var placeholder: some View {
        ZStack { Color(.secondarySystemBackground); Image(systemName: "photo").font(.system(size: 28)).foregroundStyle(.secondary) }
    }
}

private enum StoreStyle {
    static let merlot = Color(red: 0.72, green: 0, blue: 0.15)
}

#Preview { ShoppingStoreView() }
