//
//  WallpaperService.swift
//  GoatApp
//
//  Service for fetching wallpapers from Supabase Storage and database
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif
#if canImport(UIKit)
import UIKit
#endif

/// Wallpaper catalog row from Supabase database
public struct WallpaperCatalogRow: Codable, Identifiable {
    public let id: UUID
    public let name: String
    public let storagePath: String
    public let isPremium: Bool
    public let textColor: String
    public let displayOrder: Int
    public let createdAt: String?
    public let updatedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case storagePath = "storage_path"
        case isPremium = "is_premium"
        case textColor = "text_color"
        case displayOrder = "display_order"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Service for fetching wallpapers from Supabase
@MainActor
public final class WallpaperService {
    public static let shared = WallpaperService()
    
    private var client: SupabaseClient? {
        #if canImport(Supabase)
        return SupabaseClientProvider.shared.client
        #else
        return nil
        #endif
    }
    
    private let cacheDirectory: URL
    private let fileManager = FileManager.default
    
    private init() {
        // Set up cache directory for downloaded wallpaper images
        let cacheDir = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        self.cacheDirectory = cacheDir.appendingPathComponent("Wallpapers", isDirectory: true)
        
        // Create cache directory if it doesn't exist
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    // MARK: - Fetch Wallpaper Catalog
    
    /// Fetches all wallpapers from Supabase database
    public func fetchWallpaperCatalog() async throws -> [WallpaperCatalogRow] {
        #if canImport(Supabase)
        guard let client = client else {
            print("❌ WallpaperService: Supabase client is nil")
            throw NSError(domain: "WallpaperService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        print("📡 WallpaperService: Fetching wallpaper catalog from Supabase...")
        
        do {
            let response: [WallpaperCatalogRow] = try await client
                .from("wallpaper_catalog")
                .select()
                .order("display_order", ascending: true)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            print("✅ WallpaperService: Successfully fetched \(response.count) wallpapers")
            return response
        } catch {
            print("❌ WallpaperService: Error fetching wallpaper catalog: \(error)")
            throw error
        }
        #else
        throw NSError(domain: "WallpaperService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Image Download and Caching
    
    /// Gets the URL for a wallpaper image from Supabase Storage
    /// - Parameter storagePath: The storage path of the wallpaper (e.g., "wallpaper_orange_tiedye.jpg")
    /// - Returns: Public URL to the image in Supabase Storage
    public func getWallpaperURL(storagePath: String) -> URL? {
        #if canImport(Supabase)
        guard let client = client else { return nil }
        
        // Get public URL from Supabase Storage
        let bucket = client.storage.from("wallpapers")
        guard let url = try? bucket.getPublicURL(path: storagePath) else {
            print("❌ WallpaperService: Failed to get public URL for \(storagePath)")
            return nil
        }
        
        return url
        #else
        return nil
        #endif
    }
    
    /// Downloads and caches a wallpaper image
    /// - Parameters:
    ///   - storagePath: The storage path of the wallpaper
    ///   - forceRefresh: If true, re-downloads even if cached
    /// - Returns: Local file URL if successful, nil otherwise
    public func downloadAndCacheWallpaper(storagePath: String, forceRefresh: Bool = false) async throws -> URL? {
        // Check if already cached
        let localURL = cacheDirectory.appendingPathComponent(storagePath)
        if !forceRefresh && fileManager.fileExists(atPath: localURL.path) {
            print("✅ WallpaperService: Using cached image for \(storagePath)")
            return localURL
        }
        
        // Get public URL
        guard let publicURL = getWallpaperURL(storagePath: storagePath) else {
            throw NSError(domain: "WallpaperService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get wallpaper URL"])
        }
        
        print("📥 WallpaperService: Downloading \(storagePath) from \(publicURL)")
        
        // Download image
        let (data, _) = try await URLSession.shared.data(from: publicURL)
        
        // Save to cache
        try data.write(to: localURL)
        
        print("✅ WallpaperService: Successfully cached \(storagePath)")
        return localURL
    }
    
    /// Gets a cached wallpaper image or downloads it if not cached
    /// - Parameter storagePath: The storage path of the wallpaper
    /// - Returns: UIImage if successful, nil otherwise
    public func getWallpaperImage(storagePath: String) async -> UIImage? {
        #if canImport(UIKit)
        do {
            // Try to download/cache the image
            guard let localURL = try await downloadAndCacheWallpaper(storagePath: storagePath) else {
                return nil
            }
            
            // Load image from local cache
            guard let imageData = try? Data(contentsOf: localURL),
                  let image = UIImage(data: imageData) else {
                print("❌ WallpaperService: Failed to load image from cache: \(localURL.path)")
                return nil
            }
            
            return image
        } catch {
            print("❌ WallpaperService: Error getting wallpaper image: \(error)")
            return nil
        }
        #else
        return nil
        #endif
    }
    
    /// Clears the wallpaper cache
    public func clearCache() throws {
        let contents = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil)
        for file in contents {
            try fileManager.removeItem(at: file)
        }
        print("✅ WallpaperService: Cache cleared")
    }
    
    /// Gets the cache size in bytes
    public func getCacheSize() -> Int64 {
        guard let contents = try? fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        var totalSize: Int64 = 0
        for file in contents {
            if let size = try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                totalSize += Int64(size)
            }
        }
        
        return totalSize
    }
}
