import SwiftUI

struct CategorySelectorView: View {
    let categories: [String]
    @Binding var selection: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: StoreStyle.spacingSmall) {
                ForEach(categories, id: \.self) { category in
                    Button {
                        selection = category
                    } label: {
                        Text(category)
                            .font(.system(size: 12, weight: selection == category ? .semibold : .regular))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, StoreStyle.categoryHorizontalPadding)
                            .padding(.vertical, StoreStyle.categoryVerticalPadding)
                            .background(
                                selection == category ? Color(.tertiarySystemFill) : .clear,
                                in: Capsule()
                            )
                            .overlay {
                                Capsule()
                                    .stroke(Color(.separator), lineWidth: 0.7)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, StoreStyle.screenPadding)
        }
        .padding(.bottom, StoreStyle.spacingMedium)
    }
}

struct FilterSelectorView: View {
    let filters: [String]
    let selectedFilter: String?
    let onSelect: (String) -> Void

    private let expandableFilters: Set<String> = ["Brand", "Price", "Delivery"]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: StoreStyle.spacingSmall) {
                ForEach(filters, id: \.self) { filter in
                    filterButton(for: filter)
                }
            }
            .padding(.horizontal, StoreStyle.screenPadding)
        }
        .padding(.bottom, 2)
    }

    private func filterButton(for filter: String) -> some View {
        Button {
            onSelect(filter)
        } label: {
            HStack(spacing: 5) {
                if filter == "Filters" {
                    Image(systemName: "slider.horizontal.3")
                }

                Text(filter)

                if expandableFilters.contains(filter) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9))
                }
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.primary)
            .padding(.horizontal, StoreStyle.categoryHorizontalPadding)
            .padding(.vertical, 8)
            .background(selectedFilter == filter ? Color(.tertiarySystemFill) : .clear)
            .overlay {
                RoundedRectangle(cornerRadius: StoreStyle.filterCornerRadius)
                    .stroke(Color(.separator), lineWidth: 0.8)
            }
        }
        .buttonStyle(.plain)
    }
}
