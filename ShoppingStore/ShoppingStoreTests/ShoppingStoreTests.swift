import Testing
@testable import ShoppingStore

struct ShoppingStoreTests {
    @Test
    func sampleProductsHaveUniqueIdentifiers() {
        let identifiers = StoreProduct.samples.map(\.id)
        #expect(Set(identifiers).count == identifiers.count)
    }

    @Test
    func sampleProductsHaveValidPricesAndRatings() {
        for product in StoreProduct.samples {
            #expect(product.price > 0)
            #expect((0...5).contains(product.rating))
            #expect(product.reviewCount >= 0)
        }
    }

    @Test
    func offerFlagMatchesOriginalPriceAvailability() {
        for product in StoreProduct.samples {
            #expect(product.isOnOffer == (product.originalPrice != nil))
        }
    }

    @Test
    func galleryContainsThePrimaryProductImage() {
        for product in StoreProduct.samples {
            #expect(product.galleryImageURLs == [product.imageURL])
        }
    }
}
