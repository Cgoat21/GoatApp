//  SupabaseClientProvider.swift
//  GoatApp
//
//  Provides a central place to access the Supabase client if available.

import Foundation

#if canImport(Supabase)
import Supabase
#endif

enum SupabaseClientProvider {
    #if canImport(Supabase)
    static var client: SupabaseClient? { nil /* Configure your SupabaseClient here if needed */ }
    static var isConfigured: Bool { client != nil }
    #else
    static var client: Any? { nil }
    static var isConfigured: Bool { false }
    #endif
}
