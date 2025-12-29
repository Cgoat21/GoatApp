//
//  SupabaseClientProvider.swift
//  GoatApp
//
//  Provides a reusable Supabase client instance
//

import Foundation
import Supabase

/// Provides a singleton Supabase client instance
/// Configuration is read from Info.plist or environment variables
public final class SupabaseClientProvider {
    public static let shared = SupabaseClientProvider()
    
    /// The Supabase client instance (nil if configuration is missing)
    public private(set) var client: SupabaseClient?
    
    /// Whether Supabase is configured
    public var isConfigured: Bool {
        client != nil
    }
    
    private init() {
        // Read configuration from Info.plist or environment
        if let urlString = Self.getSupabaseURL(),
           let url = URL(string: urlString),
           let anonKey = Self.getSupabaseAnonKey() {
            self.client = SupabaseClient(supabaseURL: url, supabaseKey: anonKey)
        } else {
            // Don't crash - just log and set to nil
            // The app can still run without Supabase sync
            print("⚠️ Supabase configuration missing. Cloud sync will be unavailable.")
            print("""
            To enable Supabase sync, add the following to your Info.plist:
            - SUPABASE_URL: Your Supabase project URL
            - SUPABASE_ANON_KEY: Your Supabase anonymous key
            
            Or set environment variables:
            - SUPABASE_URL
            - SUPABASE_ANON_KEY
            """)
            self.client = nil
        }
    }
    
    // MARK: - Configuration Helpers
    
    /// Reads SUPABASE_URL from Info.plist, xcconfig, or environment variables
    private static func getSupabaseURL() -> String? {
        // Try Info.plist (works with both custom and generated Info.plist)
        if let url = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
           !url.isEmpty {
            return url
        }
        
        // Try environment variable (from xcconfig or scheme)
        if let url = ProcessInfo.processInfo.environment["SUPABASE_URL"],
           !url.isEmpty {
            return url
        }
        
        return nil
    }
    
    /// Reads SUPABASE_ANON_KEY from Info.plist, xcconfig, or environment variables
    private static func getSupabaseAnonKey() -> String? {
        // Try Info.plist (works with both custom and generated Info.plist)
        if let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
           !key.isEmpty {
            return key
        }
        
        // Try environment variable (from xcconfig or scheme)
        if let key = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"],
           !key.isEmpty {
            return key
        }
        
        return nil
    }
}

// MARK: - Convenience Access
/// Global convenience accessor for Supabase client (returns nil if not configured)
public var supabase: SupabaseClient? {
    SupabaseClientProvider.shared.client
}

