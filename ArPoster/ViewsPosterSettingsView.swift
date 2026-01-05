//
//  PosterSettingsView.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import SwiftUI

/// View for adjusting poster size settings
struct PosterSettingsView: View {
    @ObservedObject var viewModel: ARPosterViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var width: Float
    @State private var height: Float
    
    init(viewModel: ARPosterViewModel) {
        self.viewModel = viewModel
        _width = State(initialValue: viewModel.nextPosterSize.x)
        _height = State(initialValue: viewModel.nextPosterSize.y)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Width: \(String(format: "%.2f", width)) meters")
                            .font(.subheadline)
                        Slider(value: $width, in: 0.1...2.0, step: 0.05)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Height: \(String(format: "%.2f", height)) meters")
                            .font(.subheadline)
                        Slider(value: $height, in: 0.1...2.0, step: 0.05)
                    }
                } header: {
                    Text("Poster Dimensions")
                } footer: {
                    Text("Adjust the size of posters you place. 1 meter ≈ 3.3 feet")
                }
                
                Section {
                    HStack {
                        Text("Aspect Ratio")
                        Spacer()
                        Text(String(format: "%.2f:1", width / height))
                            .foregroundColor(.secondary)
                    }
                    
                    Button("Reset to Default") {
                        width = 0.3
                        height = 0.4
                    }
                }
                
                Section {
                    Button("Quick Sizes") {}
                        .font(.headline)
                        .disabled(true)
                    
                    Button("Portrait (30×40 cm)") {
                        width = 0.3
                        height = 0.4
                    }
                    
                    Button("Square (40×40 cm)") {
                        width = 0.4
                        height = 0.4
                    }
                    
                    Button("Landscape (50×35 cm)") {
                        width = 0.5
                        height = 0.35
                    }
                    
                    Button("Large Portrait (60×90 cm)") {
                        width = 0.6
                        height = 0.9
                    }
                }
            }
            .navigationTitle("Poster Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        viewModel.updatePosterSize(width: width, height: height)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
