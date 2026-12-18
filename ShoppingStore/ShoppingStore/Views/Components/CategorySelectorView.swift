import SwiftUI

struct CategorySelectorView: View {
    let categories: [String]
    @Binding var selection: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button { selection = category } label: {
                        Text(category)
                            .font(.system(size: 12, weight: selection == category ? .semibold : .regular))
                            .foregroundStyle(.primary).padding(.horizontal, 12).padding(.vertical, 9)
                            .background(selection == category ? Color(.tertiarySystemFill) : .clear, in: Capsule())
                            .overlay(Capsule().stroke(Color(.separator), lineWidth: 0.7))
                    }
                }
            }.padding(.horizontal, 12)
        }.padding(.bottom, 12)
    }
}

struct FilterSelectorView: View {
    let filters: [String]
    let selectedFilter: String?
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { filter in
                    Button { onSelect(filter) } label: {
                        HStack(spacing: 5) {
                            if filter == "Filters" { Image(systemName: "slider.horizontal.3") }
                            Text(filter)
                            if ["Brand", "Price", "Delivery"].contains(filter) {
                                Image(systemName: "chevron.down").font(.system(size: 9))
                            }
                        }
                        .font(.system(size: 12, weight: .medium)).foregroundStyle(.primary)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(selectedFilter == filter ? Color(.tertiarySystemFill) : .clear)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.separator), lineWidth: 0.8))
                    }
                }
            }.padding(.horizontal, 12)
        }.padding(.bottom, 2)
    }
}
