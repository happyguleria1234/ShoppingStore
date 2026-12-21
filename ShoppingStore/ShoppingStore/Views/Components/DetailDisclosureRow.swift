import SwiftUI

struct DetailDisclosureRow: View {
    let title: String
    let subtitle: String

    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            disclosureButton

            if isExpanded {
                expandedContent
            }

            Divider()
                .padding(.leading, StoreStyle.screenPadding)
        }
    }

    // MARK: - Subviews

    private var disclosureButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.22)) {
                isExpanded.toggle()
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.primary)

                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: isExpanded ? "minus" : "plus")
                    .font(.system(size: 13))
            }
            .padding(.horizontal, StoreStyle.screenPadding)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var expandedContent: some View {
        Text("Product information will appear here when the product API is connected.")
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, StoreStyle.screenPadding)
            .padding(.bottom, 15)
            .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
