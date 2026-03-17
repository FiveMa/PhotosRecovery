//
//  RecoveryViewModel.swift
//  PhotosRecovery
//
//  Created by FiveMa on 17/03/2026.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers
import Combine

@MainActor
class RecoveryViewModel: ObservableObject {
    @Published var sourceURL: URL? { didSet { resetStatus() } }
    @Published var destinationURL: URL? { didSet { resetStatus() } }
    @Published var isExtracting = false
    @Published var showProgress = false
    @Published var progress: Double = 0.0
    @Published var statusMessage: String = NSLocalizedString("ready", comment: "")
    @Published var errorMessage: String?
    
    var progressPercentage: String {
        let percent = Int(progress * 100)
        return "\(percent)%"
    }
    
    let extractor = PhotoExtractor()
    
    func resetStatus() {
        errorMessage = nil
        statusMessage = NSLocalizedString("ready", comment: "")
        showProgress = false
    }
    
    func selectSource() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.treatsFilePackagesAsDirectories = false 
        
        if #available(macOS 11.0, *) {
            if let type = UTType("com.apple.photos.library") {
                panel.allowedContentTypes = [type]
            } else {
                panel.allowedContentTypes = [.directory]
            }
        } else {
            panel.allowedFileTypes = ["photoslibrary"]
        }
        
        panel.message = NSLocalizedString("select_source_library", comment: "")
        
        if panel.runModal() == .OK {
            self.sourceURL = panel.url
        }
    }
    
    func selectDestination() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.message = NSLocalizedString("select_destination_folder", comment: "")
        
        if panel.runModal() == .OK {
            self.destinationURL = panel.url
        }
    }
    
    func startExtraction() {
        guard let source = sourceURL, let dest = destinationURL else { return }
        isExtracting = true
        showProgress = true
        errorMessage = nil
        progress = 0.0
        statusMessage = NSLocalizedString("analyzing", comment: "")
        
        Task {
            do {
                try await extractor.extractPhotos(from: source, to: dest) { current, total, message in
                    self.progress = Double(current) / Double(total)
                    self.statusMessage = message
                }
            } catch {
                self.errorMessage = error.localizedDescription
                self.statusMessage = NSLocalizedString("extraction_stopped", comment: "")
            }
            self.isExtracting = false
        }
    }
}
