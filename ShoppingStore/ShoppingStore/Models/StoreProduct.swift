import Foundation

struct StoreProduct: Identifiable, Hashable {
    // MARK: - Properties

    let id: Int
    let brand: String
    let name: String
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCount: Int
    let imageURL: String
    let category: String

    // MARK: - Product Attributes

    var isOnOffer: Bool {
        originalPrice != nil
    }

    var isTrending: Bool {
        id == 1
    }

    var isMacysExclusive: Bool {
        id == 3
    }

    /// The demo data currently has one verified image per product.
    /// The API can later provide multiple product-specific gallery URLs.
    var galleryImageURLs: [String] {
        [imageURL]
    }

    // MARK: - Sample Data

    static let samples: [StoreProduct] = [
        StoreProduct(
            id: 1,
            brand: "Lauren Ralph Lauren",
            name: "Women's Linen Shirtdress",
            price: 195,
            originalPrice: nil,
            rating: 4.5,
            reviewCount: 66,
            imageURL: "https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=1200",
            category: "Women's Clothing"
        ),
        StoreProduct(
            id: 2,
            brand: "Karl Lagerfeld Paris",
            name: "Women's Floral Collared Shirt Dress",
            price: 141.75,
            originalPrice: 189,
            rating: 4.4,
            reviewCount: 66,
            imageURL: "https://images.unsplash.com/photo-1539008835657-9e8e9680c956?w=1200",
            category: "Women's Clothing"
        ),
        StoreProduct(
            id: 3,
            brand: "I.N.C. International Concepts",
            name: "Women's Sleeveless V-Neck Linen-Blend Midi Dress",
            price: 100.88,
            originalPrice: 134.50,
            rating: 4.3,
            reviewCount: 66,
            imageURL: "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=1200",
            category: "Women's Clothing"
        ),
        StoreProduct(
            id: 4,
            brand: "Julia Jordan",
            name: "Women's Short-Sleeve V-Neck Eyelet Midi Shirt Dress",
            price: 104.25,
            originalPrice: 139,
            rating: 4.2,
            reviewCount: 66,
            imageURL: "https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=1200",
            category: "Women's Clothing"
        ),
        StoreProduct(
            id: 5,
            brand: "Lauren Ralph Lauren",
            name: "Women's Linen Shirt Dress",
            price: 195,
            originalPrice: nil,
            rating: 4.6,
            reviewCount: 42,
            imageURL: "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=1200",
            category: "Petite Clothing"
        ),
        StoreProduct(
            id: 6,
            brand: "Style & Co",
            name: "Women's Floral Summer Dress",
            price: 79.50,
            originalPrice: 99,
            rating: 4.1,
            reviewCount: 28,
            imageURL: "https://images.unsplash.com/photo-1585487000160-6ebcfceleb",
            category: "Plus Size Clothing"
        )
    ]
}
