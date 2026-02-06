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
        print("🔗 SupabaseClientProvider: Initializing...")
        print("   Checking Info.plist keys...")
        
        if let urlString = Self.getSupabaseURL(),
           let url = URL(string: urlString),
           let anonKey = Self.getSupabaseAnonKey() {
            print("🔗 SupabaseClientProvider: Creating Supabase client...")
            print("   URL: \(urlString)")
            print("   Key: \(anonKey.prefix(20))...")
            
            self.client = SupabaseClient(supabaseURL: url, supabaseKey: anonKey)
            print("✅ SupabaseClientProvider: Supabase client created successfully")
            print("   Client is configured: \(self.client != nil)")
        } else {
            // Don't crash - just log and set to nil
            // The app can still run without Supabase sync
            print("⚠️ SupabaseClientProvider: Supabase configuration missing. Cloud sync will be unavailable.")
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
            print("✅ Found SUPABASE_URL in Info.plist: \(url.prefix(30))...")
            return url
        }
        
        // Try environment variable (from xcconfig or scheme)
        if let url = ProcessInfo.processInfo.environment["SUPABASE_URL"],
           !url.isEmpty {
            print("✅ Found SUPABASE_URL in environment: \(url.prefix(30))...")
            return url
        }
        
        print("❌ SUPABASE_URL not found in Info.plist or environment")
        print("   Available Info.plist keys: \(Bundle.main.infoDictionary?.keys.sorted().joined(separator: ", ") ?? "none")")
        return nil
    }
    
    /// Reads SUPABASE_ANON_KEY from Info.plist, xcconfig, or environment variables
    private static func getSupabaseAnonKey() -> String? {
        // Try Info.plist (works with both custom and generated Info.plist)
        if let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
           !key.isEmpty {
            print("✅ Found SUPABASE_ANON_KEY in Info.plist: \(key.prefix(20))...")
            return key
        }
        
        // Try environment variable (from xcconfig or scheme)
        if let key = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"],
           !key.isEmpty {
            print("✅ Found SUPABASE_ANON_KEY in environment: \(key.prefix(20))...")
            return key
        }
        
        print("❌ SUPABASE_ANON_KEY not found in Info.plist or environment")
        return nil
    }
}

// MARK: - Convenience Access
/// Global convenience accessor for Supabase client (returns nil if not configured)
public var supabase: SupabaseClient? {
    SupabaseClientProvider.shared.client
}

