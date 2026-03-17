//
//  PhotoExtractor.swift
//  PhotosRecovery
//
//  Created by FiveMa on 17/03/2026.
//

import Foundation
import UniformTypeIdentifiers

enum RetrievalError: Error, LocalizedError {
    case folderNotFound
    case noFilesFound
    case insufficientSpace
    var errorDescription: String? {
        switch self {
        case .folderNotFound: return NSLocalizedString("folder_not_found", comment: "")
        case .noFilesFound: return NSLocalizedString("no_files_found", comment: "")
        case .insufficientSpace: return NSLocalizedString("insufficient_space", comment: "")
        }
    }
}

// MARK: - Core Logic
actor PhotoExtractor {
    func extractPhotos(from sourcePkg: URL, to destinationFolder: URL, progress: @escaping (Int, Int, String) -> Void) async throws {
        // ... (access logic remains same)
        let sourceAccess = sourcePkg.startAccessingSecurityScopedResource()
        let destAccess = destinationFolder.startAccessingSecurityScopedResource()
        
        defer {
            if sourceAccess { sourcePkg.stopAccessingSecurityScopedResource() }
            if destAccess { destinationFolder.stopAccessingSecurityScopedResource() }
        }
        
        let fileManager = FileManager.default
        let possibleDirs = ["originals", "Masters", "Resources/derivatives/originals"]
        var targetDir: URL? = nil
        
        // 1. Try common locations first
        for dir in possibleDirs {
            let path = sourcePkg.appendingPathComponent(dir)
            var isDir: ObjCBool = false
            if fileManager.fileExists(atPath: path.path, isDirectory: &isDir), isDir.boolValue {
                targetDir = path
                break
            }
        }
        
        // 2. Fallback
        if targetDir == nil {
            await MainActor.run { progress(0, 1, NSLocalizedString("searching_deep", comment: "")) }
            if let enumerator = fileManager.enumerator(at: sourcePkg, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) {
                while let url = enumerator.nextObject() as? URL {
                    if let isDir = try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory, isDir {
                        let name = url.lastPathComponent.lowercased()
                        if name == "originals" || name == "masters" {
                            targetDir = url
                            break
                        }
                    }
                }
            }
        }
        
        guard let sourceDir = targetDir else {
            throw RetrievalError.folderNotFound
        }
        
        var totalFilesCount = 0
        var totalSize: Int64 = 0
        
        if let enumerator = fileManager.enumerator(at: sourceDir, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey]) {
            while let fileURL = enumerator.nextObject() as? URL {
                if let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey]),
                   let isDir = resourceValues.isDirectory, !isDir {
                    totalFilesCount += 1
                    totalSize += Int64(resourceValues.fileSize ?? 0)
                }
            }
        }
        
        let total = totalFilesCount
        guard total > 0 else {
            throw RetrievalError.noFilesFound
        }
        
        // Check disk space
        let availableSpace = getAvailableDiskSpace(for: destinationFolder)
        if availableSpace < totalSize {
            throw RetrievalError.insufficientSpace
        }
        
        await MainActor.run { progress(0, total, NSLocalizedString("starting_extraction", comment: "")) }
        
        var currentCopiedCount = 0
        var failedCount = 0
        
        if let enumerator = fileManager.enumerator(at: sourceDir, includingPropertiesForKeys: [.isDirectoryKey]) {
            while let fileURL = enumerator.nextObject() as? URL {
                guard let isDir = try? fileURL.resourceValues(forKeys: [.isDirectoryKey]).isDirectory, !isDir else { continue }
                
                let destURL = destinationFolder.appendingPathComponent(fileURL.lastPathComponent)
                var finalDestURL = destURL
                
                var counter = 1
                while fileManager.fileExists(atPath: finalDestURL.path) {
                    let ext = destURL.pathExtension
                    let name = destURL.deletingPathExtension().lastPathComponent
                    finalDestURL = destinationFolder.appendingPathComponent("\(name)_\(counter).\(ext)")
                    counter += 1
                }
                
                do {
                    try fileManager.copyItem(at: fileURL, to: finalDestURL)
                    currentCopiedCount += 1
                } catch {
                    print("Failed to copy \(fileURL.lastPathComponent): \(error)")
                    failedCount += 1
                }
                
                if (currentCopiedCount + failedCount) % 10 == 0 || (currentCopiedCount + failedCount) == total {
                    let current = currentCopiedCount
                    let currentFailed = failedCount
                    let progressTotal = current + currentFailed
                    let totalToReport = total
                    await MainActor.run {
                        let copiedMsg = String(format: NSLocalizedString("copied_status", comment: ""), Int64(progressTotal), Int64(totalToReport))
                        let failedPart = currentFailed > 0 ? String(format: NSLocalizedString("failed_status", comment: ""), Int64(currentFailed)) : ""
                        progress(progressTotal, totalToReport, copiedMsg + failedPart)
                    }
                }
            }
        }
        
        let finalCopied = currentCopiedCount
        let finalFailed = failedCount
        let finalTotal = total
        
        let message: String
        if finalFailed > 0 {
            message = String(format: NSLocalizedString("extraction_complete_failed", comment: ""), Int64(finalCopied), Int64(finalFailed))
        } else {
            message = String(format: NSLocalizedString("extraction_complete", comment: ""), Int64(finalCopied))
        }
        
        await MainActor.run { progress(finalCopied, finalTotal, message) }
    }
    
    private func getAvailableDiskSpace(for url: URL) -> Int64 {
        let values = try? url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        return values?.volumeAvailableCapacityForImportantUsage ?? 0
    }
}
