import SwiftUI

struct AssistantSheet: View {
    @State private var question = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ask Macy's+")
                .font(.system(size: 22, weight: .bold))

            Text("Your shopping assistant")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)

            Text("Ask for outfit ideas, size guidance or product recommendations.")
                .font(.system(size: 14))

            Spacer()

            questionComposer
        }
        .padding(22)
    }

    // MARK: - Subviews

    private var questionComposer: some View {
        HStack {
            TextField("Ask a shopping question...", text: $question)
                .textFieldStyle(.roundedBorder)

            Button {
                question = ""
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.red)
            }
            .accessibilityLabel("Clear question")
        }
    }
}
