import SwiftUI

struct CreateQuoteFactView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var text: String = ""
    @State private var topic: Topic = .motivation
    @State private var author: String = ""

    var body: some View {
        Form {
            Section("Content") {
                TextEditor(text: $text)
                    .frame(minHeight: 100)
                    .scrollContentBackground(.hidden)
                    .background(Color(.systemBackground))
                Picker("Topic", selection: $topic) {
                    ForEach(Topic.allCases) { t in
                        Text(t.title).tag(t)
                    }
                }
                TextField("Author (optional)", text: $author)
                    .autocapitalization(.words)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled(false)
            }
            Section {
                Button("Submit") { dismiss() }
                Button("Cancel", role: .cancel) { dismiss() }
            }
        }
        .navigationTitle("Create")
    }
}
