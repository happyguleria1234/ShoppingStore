import SwiftUI

struct ShoppingStoreView: View {
    @StateObject private var viewModel = ShoppingStoreViewModel()
    @Namespace private var productImageTransition

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            storeContent
                .allowsHitTesting(!viewModel.isQuickViewPresented && !viewModel.isDetailPresented)
                .accessibilityHidden(viewModel.isQuickViewPresented || viewModel.isDetailPresented)

            if let product = viewModel.selectedProduct, viewModel.isQuickViewPresented {
                ProductQuickView(
                    products: viewModel.visibleProducts,
                    product: product,
                    isFavourite: { viewModel.favourites.contains($0.id) },
                    namespace: productImageTransition,
                    isDetailTransitionSource: viewModel.isDetailPresented,
                    onClose: viewModel.closeProduct,
                    onSelectProduct: viewModel.selectProduct,
                    onViewDetails: { viewModel.showDetails(for: $0) },
                    onAddToBag: { viewModel.addToBag($0) },
                    onToggleFavourite: viewModel.toggleFavourite
                )
                .zIndex(2)
                .transition(.asymmetric(
                    insertion: .move(edge: .bottom).combined(with: .opacity),
                    removal: .move(edge: .bottom).combined(with: .opacity)
                ))
            }

            if let product = viewModel.selectedProduct, viewModel.isDetailPresented {
                ProductDetailView(
                    product: product,
                    isFavourite: viewModel.favourites.contains(product.id),
                    namespace: productImageTransition,
                    searchText: $viewModel.searchText,
                    onClose: viewModel.closeDetails,
                    onSwipeDown: viewModel.returnToQuickView,
                    onAddToBag: { quantity in viewModel.addToBag(product, quantity: quantity) },
                    onAddRelatedToBag: { relatedProduct in viewModel.addToBag(relatedProduct) },
                    onToggleFavourite: { viewModel.toggleFavourite(product) }
                )
                .zIndex(3)
                // The shared product image drives the hero transition.
                // Keep the detail container stable to avoid a competing fade.
                .transition(.identity)
            }
        }
        .background(Color(.systemBackground))
        .sheet(isPresented: $viewModel.isFilterPresented) {
            FilterSheet().presentationDetents([.medium])
        }
        .sheet(isPresented: $viewModel.isAssistantPresented) {
            AssistantSheet().presentationDetents([.medium, .large])
        }
            }

    private var storeContent: some View {
        VStack(spacing: 0) {
            StoreHeaderView(
                searchText: $viewModel.searchText,
                onAssistantTap: { viewModel.isAssistantPresented = true }
            )
            CategorySelectorView(categories: viewModel.categories, selection: $viewModel.selectedCategory)
            FilterSelectorView(
                filters: viewModel.filters,
                selectedFilter: viewModel.selectedFilter,
                onSelect: viewModel.selectFilter
            )
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 22) {
                    ForEach(viewModel.visibleProducts) { product in
                        ProductCardView(
                            product: product,
                            isFavourite: viewModel.favourites.contains(product.id),
                            bagCount: viewModel.bag[product.id] ?? 0,
                            namespace: productImageTransition,
                            isImageTransitionSource: !viewModel.isQuickViewPresented && !viewModel.isDetailPresented,
                            onTap: { viewModel.open(product) },
                            onAddToBag: { viewModel.addToBag(product) },
                            onToggleFavourite: { viewModel.toggleFavourite(product) }
                        )
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
        }
    }
}
