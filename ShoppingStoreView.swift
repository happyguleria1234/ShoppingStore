import SwiftUI

// MARK: - App Entry
@main
struct ShoppingStoreApp: App {
    var body: some Scene {
        WindowGroup {
            ShoppingStoreView()
        }
    }
}

// MARK: - Models
struct StoreProduct: Identifiable, Hashable {
    let id: Int
    let brand: String
    let name: String
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCount: Int
    let imageURL: String
    let category: String
    var isOnOffer: Bool { originalPrice != nil }

    static let samples: [StoreProduct] = [
        .init(id: 1, brand: "Lauren Ralph Lauren", name: "Women's Twist-Front Collared Shirt Dress", price: 165, originalPrice: nil, rating: 4.5, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=900", category: "Women's Clothing"),
        .init(id: 2, brand: "Karl Lagerfeld Paris", name: "Women's Vertical Striped Piping Midi Dress", price: 141.75, originalPrice: 189, rating: 4.4, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1539008835657-9e8e9680c956?w=900", category: "Women's Clothing"),
        .init(id: 3, brand: "I.N.C. International Concepts", name: "Women's Sleeveless V-Neck Linen-Blend Midi Dress", price: 100.88, originalPrice: 134.50, rating: 4.3, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=900", category: "Women's Clothing"),
        .init(id: 4, brand: "Julia Jordan", name: "Women's Short-Sleeve V-Neck Eyelet Midi Shirt Dress", price: 104.25, originalPrice: 139, rating: 4.2, reviewCount: 66, imageURL: "https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=900", category: "Women's Clothing"),
        .init(id: 5, brand: "Lauren Ralph Lauren", name: "Women's Linen Shirt Dress", price: 195, originalPrice: nil, rating: 4.6, reviewCount: 42, imageURL: "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=900", category: "Petite Clothing"),
        .init(id: 6, brand: "Style & Co", name: "Women's Floral Summer Dress", price: 79.50, originalPrice: 99, rating: 4.1, reviewCount: 28, imageURL: "https://images.unsplash.com/photo-1585487000160-6ebcfceleb?w=900", category: "Plus Size Clothing")
    ]
}

// MARK: - Main Screen
struct ShoppingStoreView: View {
    @State private var products = StoreProduct.samples
    @State private var searchText = ""
    @State private var selectedCategory = "Women's Clothing"
    @State private var selectedTab = "Home"
    @State private var selectedFilter: String?
    @State private var selectedProduct: StoreProduct?
    @State private var showingProductDetail = false
    @State private var showingImageViewer = false
    @State private var favourites: Set<Int> = []
    @State private var bag: [Int: Int] = [:]
    @State private var showingFilterSheet = false
    @State private var showingAssistant = false

    private let categories = ["Women's Clothing", "Plus Size Clothing", "Petite Clothing", "Dresses", "Shoes"]
    private let filters = ["Filters", "Offers", "Brand", "Price", "Delivery"]

    private var filteredProducts: [StoreProduct] {
        products.filter { product in
            let matchesSearch = searchText.isEmpty || product.name.localizedCaseInsensitiveContains(searchText) || product.brand.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == "Women's Clothing" || product.category == selectedCategory || selectedCategory == "Dresses"
            let matchesOffer = selectedFilter != "Offers" || product.isOnOffer
            return matchesSearch && matchesCategory && matchesOffer
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            categoryScroller
            filterScroller
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 22) {
                    ForEach(filteredProducts) { product in
                        ProductCard(
                            product: product,
                            isFavourite: favourites.contains(product.id),
                            bagCount: bag[product.id] ?? 0,
                            onFavourite: { toggleFavourite(product) },
                            onAdd: { addToBag(product) },
                            onTap: { selectedProduct = product; showingProductDetail = true }
                        )
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
            bottomNavigation
        }
        .background(Color(.systemBackground))
        .sheet(isPresented: $showingProductDetail) {
            if let product = selectedProduct {
                ProductQuickView(
                    product: product,
                    isFavourite: favourites.contains(product.id),
                    onFavourite: { toggleFavourite(product) },
                    onAdd: { addToBag(product) },
                    onViewImage: { showingImageViewer = true }
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
        .fullScreenCover(isPresented: $showingImageViewer) {
            if let product = selectedProduct {
                FullScreenProductView(product: product)
            }
        }
        .sheet(isPresented: $showingFilterSheet) { FilterOptionsSheet() .presentationDetents([.medium]) }
        .sheet(isPresented: $showingAssistant) { AssistantSheet().presentationDetents([.medium, .large]) }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Button {} label: { Image(systemName: "chevron.left").font(.system(size: 18, weight: .medium)).foregroundStyle(.primary) }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search", text: $searchText).font(.system(size: 14))
                Button {} label: { Image(systemName: "barcode.viewfinder").foregroundStyle(.primary) }
            }
            .padding(.horizontal, 11).frame(height: 38).background(Color(.secondarySystemBackground)).clipShape(Capsule())
            Button { showingAssistant = true } label: {
                Text("Ask Macy's+").font(.system(size: 12, weight: .semibold)).foregroundStyle(.primary)
                    .padding(.horizontal, 10).padding(.vertical, 9).overlay(Capsule().stroke(Color.pink, lineWidth: 1.5))
            }
        }
        .padding(.horizontal, 14).padding(.top, 8).padding(.bottom, 12)
    }

    private var categoryScroller: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button { selectedCategory = category } label: {
                        Text(category).font(.system(size: 12, weight: selectedCategory == category ? .semibold : .regular))
                            .foregroundStyle(.primary).padding(.horizontal, 12).padding(.vertical, 9)
                            .background(selectedCategory == category ? Color(.tertiarySystemFill) : Color.clear)
                            .clipShape(Capsule()).overlay(Capsule().stroke(Color(.separator), lineWidth: 0.7))
                    }
                }
            }.padding(.horizontal, 12)
        }.padding(.bottom, 12)
    }

    private var filterScroller: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        if filter == "Filters" { showingFilterSheet = true }
                        else { selectedFilter = selectedFilter == filter ? nil : filter }
                    } label: {
                        HStack(spacing: 5) {
                            if filter == "Filters" { Image(systemName: "slider.horizontal.3") }
                            Text(filter)
                            if filter == "Brand" || filter == "Price" || filter == "Delivery" { Image(systemName: "chevron.down").font(.system(size: 9)) }
                        }
                        .font(.system(size: 12, weight: .medium)).foregroundStyle(.primary)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(selectedFilter == filter ? Color(.tertiarySystemFill) : Color.clear)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.separator), lineWidth: 0.8))
                    }
                }
            }.padding(.horizontal, 12)
        }.padding(.bottom, 2)
    }

    private var bottomNavigation: some View {
        HStack {
            tabButton("Home", icon: "house")
            tabButton("Shop", icon: "magnifyingglass")
            tabButton("For You", icon: "heart", hasDot: true)
            tabButton("Bag", icon: "bag", count: bag.values.reduce(0, +))
            tabButton("Jane", icon: "person")
        }
        .padding(.top, 10).padding(.bottom, 6).background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(Color(.separator).opacity(0.5)).frame(height: 0.5) }
    }

    private func tabButton(_ title: String, icon: String, hasDot: Bool = false, count: Int = 0) -> some View {
        Button { selectedTab = title } label: {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon).font(.system(size: 19, weight: selectedTab == title ? .semibold : .regular))
                    if hasDot { Circle().fill(.red).frame(width: 5, height: 5).offset(x: 3, y: -2) }
                    if count > 0 { Text("\(count)").font(.system(size: 8, weight: .bold)).foregroundStyle(.white).padding(3).background(.red, in: Circle()).offset(x: 9, y: -7) }
                }
                Text(title).font(.system(size: 10, weight: selectedTab == title ? .semibold : .regular))
            }.foregroundStyle(selectedTab == title ? Color.red : Color.primary).frame(maxWidth: .infinity)
        }
    }

    private func toggleFavourite(_ product: StoreProduct) {
        if favourites.contains(product.id) { favourites.remove(product.id) } else { favourites.insert(product.id) }
    }

    private func addToBag(_ product: StoreProduct) { bag[product.id, default: 0] += 1 }
}

// MARK: - Product Card
struct ProductCard: View {
    let product: StoreProduct
    let isFavourite: Bool
    let bagCount: Int
    let onFavourite: () -> Void
    let onAdd: () -> Void
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ZStack(alignment: .topTrailing) {
                Button(action: onTap) {
                    RemoteProductImage(url: product.imageURL).frame(maxWidth: .infinity).frame(height: 205).clipped()
                }.buttonStyle(.plain)
                Button(action: onAdd) {
                    Image(systemName: bagCount > 0 ? "checkmark" : "plus")
                        .font(.system(size: 14, weight: .medium)).foregroundStyle(.primary)
                        .frame(width: 30, height: 30).background(.white.opacity(0.95), in: Circle())
                }.padding(8)
            }
            Text(product.brand).font(.system(size: 11, weight: .semibold)).lineLimit(1)
            Text(product.name).font(.system(size: 11)).lineLimit(2).frame(height: 29, alignment: .topLeading)
            HStack(spacing: 5) {
                Text(product.originalPrice == nil ? "$\(product.price, specifier: "%.2f")" : "Now $\(product.price, specifier: "%.2f")")
                    .font(.system(size: 12, weight: .semibold)).foregroundStyle(product.isOnOffer ? .red : .primary)
                if let oldPrice = product.originalPrice {
                    Text("$\(oldPrice, specifier: "%.2f")").font(.system(size: 10)).strikethrough().foregroundStyle(.secondary)
                }
            }
            if let oldPrice = product.originalPrice {
                Text("(25% off)").font(.system(size: 10, weight: .medium)).foregroundStyle(.red)
            }
            HStack(spacing: 3) {
                ForEach(0..<5) { index in Image(systemName: index < Int(product.rating.rounded()) ? "star.fill" : "star").font(.system(size: 9)) }
                Text("(\(product.reviewCount))").font(.system(size: 9)).foregroundStyle(.secondary)
                Spacer()
                Button(action: onFavourite) { Image(systemName: isFavourite ? "heart.fill" : "heart").font(.system(size: 15)).foregroundStyle(isFavourite ? .red : .primary) }
            }.padding(.top, 2)
        }
    }
}

// MARK: - Quick Product Preview
struct ProductQuickView: View {
    let product: StoreProduct
    let isFavourite: Bool
    let onFavourite: () -> Void
    let onAdd: () -> Void
    let onViewImage: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(product.brand).font(.system(size: 13, weight: .semibold))
                    Text(product.name).font(.system(size: 12)).lineLimit(1)
                }
                Spacer()
                Button {} label: { Image(systemName: "square.and.arrow.up").font(.system(size: 18)).foregroundStyle(.primary) }
                Button(action: onFavourite) { Image(systemName: isFavourite ? "heart.fill" : "heart").font(.system(size: 19)).foregroundStyle(isFavourite ? .red : .primary) }
            }.padding(.horizontal, 18).padding(.vertical, 12)
            Button(action: onViewImage) {
                RemoteProductImage(url: product.imageURL).frame(maxWidth: .infinity).frame(height: 270).clipped()
            }.buttonStyle(.plain)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("$\(product.price, specifier: "%.2f")").font(.system(size: 17, weight: .semibold))
                    Label("\(product.rating, specifier: "%.1f")", systemImage: "star.fill").font(.system(size: 11)).foregroundStyle(.secondary)
                }
                Spacer()
                Button("View details") { onViewImage() }
                    .font(.system(size: 12, weight: .semibold)).foregroundStyle(.primary)
                    .frame(width: 125, height: 42).overlay(RoundedRectangle(cornerRadius: 5).stroke(.primary, lineWidth: 1))
                Button(action: onAdd) {
                    Text("Add to bag").font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                        .frame(width: 125, height: 42).background(Color(red: 0.72, green: 0.0, blue: 0.15)).clipShape(RoundedRectangle(cornerRadius: 5))
                }
            }.padding(16)
        }
    }
}

// MARK: - Full Screen Product Image
struct FullScreenProductView: View {
    let product: StoreProduct
    @Environment(\.dismiss) private var dismiss
    @State private var zoomed = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            RemoteProductImage(url: product.imageURL)
                .scaledToFit().scaleEffect(zoomed ? 1.5 : 1)
                .onTapGesture { withAnimation(.spring()) { zoomed.toggle() } }
            HStack {
                Button { dismiss() } label: { Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white).padding(11).background(.black.opacity(0.35), in: Circle()) }
                Spacer()
                Text("\(product.brand)\n\(product.name)").font(.system(size: 12, weight: .medium)).multilineTextAlignment(.center).foregroundStyle(.white)
                Spacer()
                Image(systemName: "heart").font(.system(size: 19)).foregroundStyle(.white)
            }.padding(.horizontal, 18).padding(.top, 16)
        }
        .statusBarHidden()
    }
}

// MARK: - Filter & Assistant Sheets
struct FilterOptionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var offersOnly = false
    @State private var selectedSort = "Recommended"
    var body: some View {
        NavigationView {
            Form {
                Section("Deals") { Toggle("On sale", isOn: $offersOnly) }
                Section("Sort by") {
                    Picker("Sort", selection: $selectedSort) {
                        Text("Recommended").tag("Recommended")
                        Text("Price: low to high").tag("Price: low to high")
                        Text("Price: high to low").tag("Price: high to low")
                        Text("Top rated").tag("Top rated")
                    }
                }
            }
            .navigationTitle("Filters")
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

// MARK: - Reusable Remote Image
struct RemoteProductImage: View {
    let url: String
    var body: some View {
        AsyncImage(url: URL(string: url)) { phase in
            switch phase {
            case .success(let image): image.resizable().scaledToFill()
            case .failure(_): placeholder
            case .empty: ZStack { Color(.secondarySystemBackground); ProgressView() }
            @unknown default: placeholder
            }
        }
        .background(Color(.secondarySystemBackground))
    }
    private var placeholder: some View {
        ZStack { Color(.secondarySystemBackground); Image(systemName: "photo").font(.system(size: 28)).foregroundStyle(.secondary) }
    }
}

#Preview {
    ShoppingStoreView()
}
