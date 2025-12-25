import Foundation
import UIKit

final class PhotoStorageService {
    static let shared = PhotoStorageService()
    
    private let fileManager = FileManager.default
    private let photosDirectoryName = "TaskPhotos"
    
    private var photosDirectory: URL {
        let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let photosDir = documentsDirectory.appendingPathComponent(photosDirectoryName)
        
        if !fileManager.fileExists(atPath: photosDir.path) {
            try? fileManager.createDirectory(at: photosDir, withIntermediateDirectories: true)
        }
        
        return photosDir
    }
    
    private init() {}
    
    func savePhoto(_ image: UIImage, for taskId: UUID) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            AppLogger.error("Failed to convert image to JPEG data", category: .storage)
            return nil
        }
        
        let fileName = "\(taskId.uuidString)_\(UUID().uuidString).jpg"
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        
        do {
            try imageData.write(to: fileURL)
            AppLogger.info("Photo saved: \(fileName)", category: .storage)
            return fileName
        } catch {
            AppLogger.error("Failed to save photo: \(error.localizedDescription)", category: .storage)
            return nil
        }
    }
    
    func loadPhoto(fileName: String) -> UIImage? {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        
        guard fileManager.fileExists(atPath: fileURL.path),
              let imageData = try? Data(contentsOf: fileURL),
              let image = UIImage(data: imageData) else {
            return nil
        }
        
        return image
    }
    
    func deletePhoto(fileName: String) {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        
        if fileManager.fileExists(atPath: fileURL.path) {
            try? fileManager.removeItem(at: fileURL)
            AppLogger.info("Photo deleted: \(fileName)", category: .storage)
        }
    }
    
    func deletePhotos(fileNames: [String]) {
        for fileName in fileNames {
            deletePhoto(fileName: fileName)
        }
    }
}

