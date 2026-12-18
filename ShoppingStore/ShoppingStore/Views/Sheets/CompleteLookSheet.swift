import SwiftUI

struct CompleteLookSheet: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("Complete the look").font(.system(size: 22, weight: .bold))
                Text("Pieces selected to pair with this item.").font(.system(size: 14)).foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    Image(systemName: "handbag").font(.system(size: 30))
                        .frame(width: 76, height: 90).background(Color(.secondarySystemBackground))
                    VStack(alignment: .leading) {
                        Text("Accessories edit").font(.system(size: 14, weight: .semibold))
                        Text("Suggested styling pieces").font(.system(size: 12)).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding(20)
            .navigationTitle("Style it your way")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
