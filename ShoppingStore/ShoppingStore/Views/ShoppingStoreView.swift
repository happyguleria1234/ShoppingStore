import SwiftUI

struct ShoppingStoreView: View {
    // MARK: - State

    @StateObject private var viewModel = ShoppingStoreViewModel()
    @Namespace private var productImageTransition
    @State private var detailDismissalDrag: CGFloat = 0

    // MARK: - Layout

    private let columns = [
        GridItem(.flexible(), spacing: StoreStyle.spacingMedium),
        GridItem(.flexible(), spacing: StoreStyle.spacingMedium)
    ]

    // MARK: - Body

    var body: some View {
        ZStack {
            storeContent
                .allowsHitTesting(!isProductFlowPresented)
                .accessibilityHidden(isProductFlowPresented)

            quickViewOverlay
            detailOverlay
        }
        .background(Color(.systemBackground))
        .sheet(isPresented: $viewModel.isFilterPresented) {
            FilterSheet()
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $viewModel.isAssistantPresented) {
            AssistantSheet()
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - State Helpers

    private var isProductFlowPresented: Bool {
        viewModel.isQuickViewPresented || viewModel.isDetailPresented
    }

    // MARK: - Product Overlays

    @ViewBuilder
    private var quickViewOverlay: some View {
        if let product = viewModel.selectedProduct, viewModel.isQuickViewPresented {
            ProductQuickView(
                products: viewModel.visibleProducts,
                product: product,
                isFavourite: { viewModel.favourites.contains($0.id) },
                namespace: productImageTransition,
                isDetailTransitionSource: viewModel.isDetailPresented,
                detailDismissalDrag: detailDismissalDrag,
                onClose: viewModel.closeProduct,
                onSelectProduct: viewModel.selectProduct,
                onViewDetails: { viewModel.showDetails(for: $0) },
                onAddToBag: { viewModel.addToBag($0) },
                onToggleFavourite: viewModel.toggleFavourite
            )
            .zIndex(2)
            .transition(
                .asymmetric(
                    insertion: .move(edge: .bottom).combined(with: .opacity),
                    removal: .move(edge: .bottom).combined(with: .opacity)
                )
            )
        }
    }

    @ViewBuilder
    private var detailOverlay: some View {
        if let product = viewModel.selectedProduct, viewModel.isDetailPresented {
            ProductDetailView(
                product: product,
                isFavourite: viewModel.favourites.contains(product.id),
                namespace: productImageTransition,
                dismissalDrag: $detailDismissalDrag,
                searchText: $viewModel.searchText,
                onClose: viewModel.closeDetails,
                onSwipeDown: viewModel.returnToQuickView,
                onAddToBag: { quantity in
                    viewModel.addToBag(product, quantity: quantity)
                },
                onAddRelatedToBag: { relatedProduct in
                    viewModel.addToBag(relatedProduct)
                },
                onToggleFavourite: {
                    viewModel.toggleFavourite(product)
                }
            )
            .zIndex(3)
            // Keep the detail container stable for the hero transition.
            .transition(.identity)
        }
    }

    // MARK: - Store Content

    private var storeContent: some View {
        VStack(spacing: 0) {
            StoreHeaderView(
                searchText: $viewModel.searchText,
                onAssistantTap: {
                    viewModel.isAssistantPresented = true
                }
            )

            CategorySelectorView(
                categories: viewModel.categories,
                selection: $viewModel.selectedCategory
            )

            FilterSelectorView(
                filters: viewModel.filters,
                selectedFilter: viewModel.selectedFilter,
                onSelect: viewModel.selectFilter
            )

            productGrid
        }
    }

    private var productGrid: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 22) {
                ForEach(viewModel.visibleProducts) { product in
                    ProductCardView(
                        product: product,
                        isFavourite: viewModel.favourites.contains(product.id),
                        bagCount: viewModel.bag[product.id] ?? 0,
                        namespace: productImageTransition,
                        isImageTransitionSource: !isProductFlowPresented,
                        onTap: {
                            viewModel.open(product)
                        },
                        onAddToBag: {
                            viewModel.addToBag(product)
                        },
                        onToggleFavourite: {
                            viewModel.toggleFavourite(product)
                        }
                    )
                }
            }
            .padding(.horizontal, StoreStyle.screenPadding)
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
    }
}
