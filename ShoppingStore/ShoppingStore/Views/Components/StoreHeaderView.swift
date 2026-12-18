import SwiftUI

struct StoreHeaderView: View {
    @Binding var searchText: String
    let onAssistantTap: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button {} label: { Image(systemName: "chevron.left").foregroundStyle(.primary) }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search", text: $searchText).font(.system(size: 14))
                Image(systemName: "barcode.viewfinder")
            }
            .padding(.horizontal, 11).frame(height: 38)
            .background(Color(.secondarySystemBackground), in: Capsule())
            Button(action: onAssistantTap) {
                Text("Ask Macy's+").font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary).padding(.horizontal, 10).padding(.vertical, 9)
                    .overlay(Capsule().stroke(Color.pink, lineWidth: 1.5))
            }
        }.padding(.horizontal, 14).padding(.top, 8).padding(.bottom, 12)
    }
}
