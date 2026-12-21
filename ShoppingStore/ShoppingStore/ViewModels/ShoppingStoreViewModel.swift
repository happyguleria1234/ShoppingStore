import Combine
import Foundation
import SwiftUI

@MainActor
final class ShoppingStoreViewModel: ObservableObject {
    // MARK: - Published State

    @Published var searchText = ""
    @Published var selectedCategory = "Women's Clothing"
    @Published var selectedFilter: String?
    @Published var selectedTab = "Home"
    @Published var selectedProduct: StoreProduct?
    @Published var isQuickViewPresented = false
    @Published var isDetailPresented = false
    @Published var favourites: Set<Int> = []
    @Published var bag: [Int: Int] = [:]
    @Published var isFilterPresented = false
    @Published var isAssistantPresented = false

    // MARK: - Data

    let categories = [
        "Women's Clothing",
        "Plus Size Clothing",
        "Petite Clothing",
        "Dresses",
        "Shoes"
    ]

    let filters = ["Filters", "Offers", "Brand", "Price", "Delivery"]

    private let products = StoreProduct.samples

    // MARK: - Computed Properties

    var visibleProducts: [StoreProduct] {
        products.filter { product in
            let matchesSearch = searchText.isEmpty ||
                product.name.localizedCaseInsensitiveContains(searchText) ||
                product.brand.localizedCaseInsensitiveContains(searchText)

            let matchesCategory = selectedCategory == "Women's Clothing" ||
                product.category == selectedCategory ||
                selectedCategory == "Dresses"

            let matchesOffer = selectedFilter != "Offers" || product.isOnOffer

            return matchesSearch && matchesCategory && matchesOffer
        }
    }

    var bagItemCount: Int {
        bag.values.reduce(0, +)
    }

    // MARK: - Product Navigation

    func open(_ product: StoreProduct) {
        selectedProduct = product

        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) {
            isQuickViewPresented = true
        }
    }

    func selectProduct(_ product: StoreProduct) {
        guard selectedProduct?.id != product.id else {
            return
        }

        selectedProduct = product
    }

    /// Presents details above the existing quick view without removing the carousel.
    func showDetails(for product: StoreProduct? = nil) {
        if let product {
            selectedProduct = product
        }

        withAnimation(.spring(response: 0.52, dampingFraction: 0.88)) {
            isDetailPresented = true
        }
    }

    /// A downward drag on details returns to the same carousel card.
    func returnToQuickView() {
        withAnimation(.spring(response: 0.48, dampingFraction: 0.88)) {
            isDetailPresented = false
            isQuickViewPresented = true
        }
    }

    /// Closing details exits the product flow and returns to the product list.
    func closeDetails() {
        dismissProductFlow()
    }

    /// Closes the quick view and any detail layer above it.
    func closeProduct() {
        dismissProductFlow()
    }

    /// Retains the selected product until the dismissal animation completes.
    private func dismissProductFlow() {
        withAnimation(
            .spring(response: 0.48, dampingFraction: 0.88),
            completionCriteria: .logicallyComplete
        ) {
            isDetailPresented = false
            isQuickViewPresented = false
        } completion: {
            self.selectedProduct = nil
        }
    }

    // MARK: - Shopping Actions

    func addToBag(_ product: StoreProduct, quantity: Int = 1) {
        bag[product.id, default: 0] += quantity
    }

    func toggleFavourite(_ product: StoreProduct) {
        if favourites.contains(product.id) {
            favourites.remove(product.id)
        } else {
            favourites.insert(product.id)
        }
    }

    // MARK: - Filtering

    func selectFilter(_ filter: String) {
        guard filter != "Filters" else {
            isFilterPresented = true
            return
        }

        selectedFilter = selectedFilter == filter ? nil : filter
    }
}
