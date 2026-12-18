import SwiftUI

struct RemoteProductImage: View {
    let url: String

    var body: some View {
        AsyncImage(url: URL(string: url)) { phase in
            switch phase {
            case .success(let image): image.resizable().scaledToFill()
            case .failure: placeholder
            case .empty:
                ZStack { Color(.secondarySystemBackground); ProgressView() }
            @unknown default: placeholder
            }
        }
        .background(Color(.secondarySystemBackground))
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        ZStack {
            Color(.secondarySystemBackground)
            Image(systemName: "photo").font(.system(size: 28)).foregroundStyle(.secondary)
        }
    }
}
