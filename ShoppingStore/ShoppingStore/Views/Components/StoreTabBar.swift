import SwiftUI

struct StoreTabBar: View {
    @Binding var selection: String
    let bagCount: Int
    private let tabs = [("Home", "house"), ("Shop", "magnifyingglass"), ("For You", "heart"), ("Bag", "bag"), ("Jane", "person")]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.0) { tab in
                Button { selection = tab.0 } label: {
                    VStack(spacing: 5) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.1).font(.system(size: 19, weight: selection == tab.0 ? .semibold : .regular))
                            if tab.0 == "Bag", bagCount > 0 {
                                Text("\(bagCount)").font(.system(size: 8, weight: .bold)).foregroundStyle(.white)
                                    .padding(3).background(.red, in: Circle()).offset(x: 9, y: -7)
                            }
                        }
                        Text(tab.0).font(.system(size: 10, weight: selection == tab.0 ? .semibold : .regular))
                    }
                    .foregroundStyle(selection == tab.0 ? StoreStyle.merlot : Color.primary)
                    .frame(maxWidth: .infinity).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
        }
        .padding(.top, 11).padding(.bottom, 7).background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(Color(.separator).opacity(0.5)).frame(height: 0.5) }
    }
}
