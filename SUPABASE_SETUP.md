# 🔧 Supabase Setup Guide

## Step 1: Add Supabase Swift Package

1. Open your project in Xcode
2. Go to **File → Add Package Dependencies...**
3. Enter the package URL: `https://github.com/supabase/supabase-swift`
4. Click **Add Package**
5. Select the **Supabase** product and add it to your **GoatApp** target
6. Click **Add Package**

## Step 2: Configure Supabase Keys

You have two options for storing your Supabase credentials:

### Option A: Info.plist (Recommended for now)

1. In Xcode, select your **GoatApp** target
2. Go to the **Info** tab
3. Click the **+** button to add a new key
4. Add the following keys:

   - **Key**: `SUPABASE_URL`
     - **Type**: String
     - **Value**: `https://your-project.supabase.co`
   
   - **Key**: `SUPABASE_ANON_KEY`
     - **Type**: String
     - **Value**: `your-anon-key-here`

### Option B: Create xcconfig file (Better for production)

1. Create a new file: **File → New → File → Configuration Settings File**
2. Name it `Config.xcconfig`
3. Add to the file:
   ```
   SUPABASE_URL = https://your-project.supabase.co
   SUPABASE_ANON_KEY = your-anon-key-here
   ```
4. In your target's **Build Settings**, set **Configuration File** to `Config.xcconfig`
5. Update `SupabaseClientProvider.swift` to read from `ProcessInfo.processInfo.environment` or use `$(SUPABASE_URL)` syntax

### Option C: Environment Variables (For development)

Set environment variables in your Xcode scheme:
1. **Product → Scheme → Edit Scheme...**
2. **Run → Arguments → Environment Variables**
3. Add:
   - `SUPABASE_URL` = `https://your-project.supabase.co`
   - `SUPABASE_ANON_KEY` = `your-anon-key-here`

## Step 3: Get Your Supabase Credentials

1. Go to [supabase.com](https://supabase.com) and sign in
2. Select your project (or create a new one)
3. Go to **Settings → API**
4. Copy:
   - **Project URL** → Use as `SUPABASE_URL`
   - **anon/public key** → Use as `SUPABASE_ANON_KEY`

## Step 4: Verify Setup

The `SupabaseClientProvider` is ready to use. Access the client via:

```swift
import Supabase

// Option 1: Use the singleton
let client = SupabaseClientProvider.shared.client

// Option 2: Use the convenience global
let client = supabase
```

## Troubleshooting

- **Build Error**: Make sure you added the Supabase package to the correct target
- **Runtime Error**: Verify your keys are correctly set in Info.plist or environment variables
- **Missing Keys**: The app will crash with a helpful error message if keys are missing

