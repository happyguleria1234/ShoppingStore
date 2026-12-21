import SwiftUI

struct FilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var offersOnly = false
    @State private var selectedSort = "Recommended"

    private let sortOptions = [
        "Recommended",
        "Price: low to high",
        "Price: high to low",
        "Top rated"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Deals") {
                    Toggle("On sale", isOn: $offersOnly)
                }

                Section("Sort by") {
                    Picker("Sort", selection: $selectedSort) {
                        ForEach(sortOptions, id: \.self) { option in
                            Text(option)
                                .tag(option)
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
