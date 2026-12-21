import SwiftUI

struct StoreTabBar: View {
    // MARK: - Properties

    @Binding var selection: String
    let bagCount: Int

    private let tabs = [
        ("Home", "house"),
        ("Shop", "magnifyingglass"),
        ("For You", "heart"),
        ("Bag", "bag"),
        ("Jane", "person")
    ]

    // MARK: - Body

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.0) { tab in
                tabButton(title: tab.0, symbol: tab.1)
            }
        }
        .padding(.top, 11)
        .padding(.bottom, 7)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color(.separator).opacity(0.5))
                .frame(height: 0.5)
        }
    }

    // MARK: - Subviews

    private func tabButton(title: String, symbol: String) -> some View {
        Button {
            selection = title
        } label: {
            VStack(spacing: 5) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: symbol)
                        .font(.system(size: 19, weight: selection == title ? .semibold : .regular))

                    if title == "Bag", bagCount > 0 {
                        Text("\(bagCount)")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(3)
                            .background(.red, in: Circle())
                            .offset(x: 9, y: -7)
                    }
                }

                Text(title)
                    .font(.system(size: 10, weight: selection == title ? .semibold : .regular))
            }
            .foregroundStyle(selection == title ? StoreStyle.merlot : Color.primary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
