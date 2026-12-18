import SwiftUI

struct DetailDisclosureRow: View {
    let title: String
    let subtitle: String
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.22)) { isExpanded.toggle() }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.primary)
                        Text(subtitle).font(.system(size: 12)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "minus" : "plus").font(.system(size: 13))
                }
                .padding(.horizontal, 20).padding(.vertical, 15).contentShape(Rectangle())
            }.buttonStyle(.plain)

            if isExpanded {
                Text("Product information will appear here when the product API is connected.")
                    .font(.system(size: 12)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20).padding(.bottom, 15)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            Divider().padding(.leading, 20)
        }
    }
}
