import SwiftUI

struct FilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var offersOnly = false
    @State private var selectedSort = "Recommended"

    var body: some View {
        NavigationStack {
            Form {
                Section("Deals") { Toggle("On sale", isOn: $offersOnly) }
                Section("Sort by") {
                    Picker("Sort", selection: $selectedSort) {
                        Text("Recommended").tag("Recommended")
                        Text("Price: low to high").tag("Price: low to high")
                        Text("Price: high to low").tag("Price: high to low")
                        Text("Top rated").tag("Top rated")
                    }
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
