//
//  ContentView.swift
//  PhotosRecovery
//
//  Created by FiveMa on 17/03/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RecoveryViewModel()
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.accentColor.opacity(0.1), Color(NSColor.windowBackgroundColor)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Spacer()
                    
                    headerSection
                        .padding(.bottom, 30)
                    
                    VStack(spacing: 16) {
                        SelectionCard(
                            title: NSLocalizedString("source_library", comment: ""),
                            icon: "photo.on.rectangle.angled",
                            url: viewModel.sourceURL,
                            action: viewModel.selectSource
                        )
                        
                        SelectionCard(
                            title: NSLocalizedString("destination", comment: ""),
                            icon: "folder",
                            url: viewModel.destinationURL,
                            action: viewModel.selectDestination
                        )
                    }
                    .padding(.horizontal, 30)
                    
                    if viewModel.errorMessage != nil {
                        errorDisplay
                            .padding(.top, 20)
                    }
                    
                    Spacer()
                }
                
                Divider()
                    .opacity(0.1)
                
                actionButton
                    .padding(.top, 16)
                    .padding(.bottom, 24)
            }
        }
        .frame(minWidth: 600, minHeight: 450)
    }
    
    // MARK: - Subviews
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text(NSLocalizedString("app_title", comment: ""))
                .font(.system(size: 34, weight: .black, design: .rounded))
            
            Text(NSLocalizedString("app_description", comment: ""))
                .font(.system(.body, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    @ViewBuilder
    private var errorDisplay: some View {
        if let error = viewModel.errorMessage {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                Text(error)
            }
            .foregroundColor(.white)
            .font(.system(.callout, design: .rounded, weight: .medium))
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.red.opacity(0.9))
            .cornerRadius(12)
            .padding(.horizontal, 30)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
    
    // progressSection property can be removed or left unused, but I'll remove it for cleanliness
    
    private var actionButton: some View {
        Button(action: {
            withAnimation(.spring()) {
                viewModel.startExtraction()
            }
        }) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Base Background
                    if viewModel.sourceURL != nil && viewModel.destinationURL != nil && !viewModel.isExtracting {
                        Color.gray.opacity(0.1)
                    } else if viewModel.isExtracting {
                        Color.accentColor.opacity(0.1)
                    } else {
                        Color.gray.opacity(0.1)
                    }
                    
                    // Progress Fill
                    if viewModel.isExtracting || (viewModel.showProgress && viewModel.progress == 1.0) {
                        Rectangle()
                            .fill(LinearGradient(colors: [.accentColor, .accentColor.opacity(0.8)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geometry.size.width * CGFloat(viewModel.progress))
                    } else if viewModel.sourceURL != nil && viewModel.destinationURL != nil {
                        // Static fill for "Ready" state
                        Color.accentColor
                    }
                    
                    // Content
                    HStack {
                        if viewModel.isExtracting {
                            ProgressView()
                                .controlSize(.small)
                                .padding(.trailing, 12)
                            
                            Text(viewModel.progressPercentage)
                                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                        }
                        
                        Text(viewModel.isExtracting ? NSLocalizedString("extracting", comment: "") : (viewModel.showProgress && viewModel.progress == 1.0 ? viewModel.statusMessage : NSLocalizedString("start_extraction", comment: "")))
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .shadow(radius: 1)
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .foregroundColor(viewModel.isExtracting || (viewModel.sourceURL != nil && viewModel.destinationURL != nil) ? .white : .secondary)
                }
            }
            .frame(height: 50)
            .cornerRadius(12)
            .shadow(color: viewModel.isExtracting ? .clear : Color.accentColor.opacity(0.2), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(viewModel.sourceURL == nil || viewModel.destinationURL == nil || viewModel.isExtracting)
        .padding(.horizontal, 30)
        .scaleEffect(viewModel.isExtracting ? 0.98 : 1.0)
    }
}

#Preview {
    ContentView()
}
