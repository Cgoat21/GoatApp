//
//  FlagFactSheet.swift
//  GoatApp
//
//  Sheet for flagging facts for content moderation
//

import SwiftUI

struct FlagFactSheet: View {
    let factId: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFlagType: String = "inaccurate"
    @State private var flagReason: String = ""
    @State private var isSubmitting = false
    @State private var showSuccessAlert = false
    
    private let flagTypes = [
        ("inaccurate", "Inaccurate", "The fact contains incorrect information"),
        ("inappropriate", "Inappropriate", "The fact contains inappropriate content"),
        ("spam", "Spam", "This appears to be spam"),
        ("duplicate", "Duplicate", "This fact is a duplicate"),
        ("other", "Other", "Other reason")
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Why are you flagging this fact?")) {
                    Picker("Flag Type", selection: $selectedFlagType) {
                        ForEach(flagTypes, id: \.0) { type in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(type.1)
                                    .font(.system(size: 16, weight: .medium))
                                Text(type.2)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            .tag(type.0)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section(header: Text("Additional Details (Optional)")) {
                    TextEditor(text: $flagReason)
                        .frame(minHeight: 100)
                        .scrollContentBackground(.hidden)
                        .background(Color(.systemBackground))
                }
                
                Section {
                    Button {
                        submitFlag()
                    } label: {
                        HStack {
                            if isSubmitting {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isSubmitting ? "Submitting..." : "Submit Flag")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(isSubmitting || selectedFlagType.isEmpty)
                }
            }
            .navigationTitle("Flag Fact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Flag Submitted", isPresented: $showSuccessAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Thank you for your report. We'll review it shortly.")
            }
        }
    }
    
    private func submitFlag() {
        isSubmitting = true
        
        Task {
            do {
                _ = try await FactService.shared.flagFact(
                    factId: factId,
                    flagType: selectedFlagType,
                    flagReason: flagReason.isEmpty ? nil : flagReason,
                    reportedBy: nil // Could use user ID if authenticated
                )
                
                await MainActor.run {
                    isSubmitting = false
                    showSuccessAlert = true
                }
            } catch {
                print("❌ Failed to flag fact: \(error)")
                await MainActor.run {
                    isSubmitting = false
                }
            }
        }
    }
}

