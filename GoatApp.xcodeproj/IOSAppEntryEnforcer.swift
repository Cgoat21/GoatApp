//  IOSAppEntryEnforcer.swift
//  GoatApp
//
//  Ensures that the SwiftUI @main app is the active entry point for iOS builds.
//  This file does not modify other mains, but exists to prevent accidental linkage issues.

import Foundation
import SwiftUI

// No code needed here; presence of a SwiftUI @main (GoatAppApp) is sufficient.
// This file is included in the iOS app target only.

