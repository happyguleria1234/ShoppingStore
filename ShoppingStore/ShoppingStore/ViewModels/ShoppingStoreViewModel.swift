import Foundation
import Combine
import SwiftUI

@MainActor
final class ShoppingStoreViewModel: ObservableObject {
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

    let categories = ["Women's Clothing", "Plus Size Clothing", "Petite Clothing", "Dresses", "Shoes"]
    let filters = ["Filters", "Offers", "Brand", "Price", "Delivery"]
    private let products = StoreProduct.samples

    var visibleProducts: [StoreProduct] {
        products.filter { product in
            let matchesSearch = searchText.isEmpty ||
                product.name.localizedCaseInsensitiveContains(searchText) ||
                product.brand.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == "Women's Clothing" ||
                product.category == selectedCategory || selectedCategory == "Dresses"
            let matchesOffer = selectedFilter != "Offers" || product.isOnOffer
            return matchesSearch && matchesCategory && matchesOffer
        }
    }

    var bagItemCount: Int { bag.values.reduce(0, +) }

    func open(_ product: StoreProduct) {
        selectedProduct = product
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) {
            isQuickViewPresented = true
        }
    }

    func selectProduct(_ product: StoreProduct) {
        guard selectedProduct?.id != product.id else { return }
        selectedProduct = product
    }

    /// Presents details above the existing quick view without removing the carousel.
    func showDetails(for product: StoreProduct? = nil) {
        if let product { selectedProduct = product }
        withAnimation(.spring(response: 0.52, dampingFraction: 0.88)) {
            isDetailPresented = true
        }
    }

    /// Closes only the detail layer, revealing the same quick-view instance underneath.
    func closeDetails() {
        // Ensure the carousel is visible again even if it was hidden by an
        // earlier presentation state or a stale local build.
        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
            isQuickViewPresented = true
            isDetailPresented = false
        }
    }

    func closeProduct() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.88)) {
            isQuickViewPresented = false
            isDetailPresented = false
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            if !isQuickViewPresented && !isDetailPresented {
                selectedProduct = nil
            }
        }
    }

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

    func selectFilter(_ filter: String) {
        if filter == "Filters" {
            isFilterPresented = true
        } else {
            selectedFilter = selectedFilter == filter ? nil : filter
        }
    }
}
