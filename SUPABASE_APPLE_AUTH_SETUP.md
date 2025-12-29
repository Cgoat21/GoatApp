# 🍎 Sign in with Apple Setup for Supabase

This guide walks through enabling Sign in with Apple authentication for your GoatApp using Supabase.

## Prerequisites

- Active Supabase project
- Apple Developer account
- Xcode project with bundle identifier configured

---

## Step 1: Apple Developer Portal Setup

### 1.1 Create/Verify App ID

- [ ] Go to [Apple Developer Portal](https://developer.apple.com/account/)
- [ ] Navigate to **Certificates, Identifiers & Profiles**
- [ ] Select **Identifiers** → **App IDs**
- [ ] Find or create your App ID (e.g., `com.yourcompany.goatapp`)
- [ ] Ensure **Sign In with Apple** capability is **enabled**
- [ ] Click **Save**

### 1.2 Create Services ID (Client ID)

- [ ] In **Identifiers**, select **Services IDs**
- [ ] Click the **+** button to create a new Services ID
- [ ] Enter a **Description** (e.g., "GoatApp Sign In with Apple")
- [ ] Enter an **Identifier** (e.g., `com.yourcompany.goatapp.signin`)
  - ⚠️ **Note**: This will be your **Client ID** in Supabase
- [ ] Check **Sign In with Apple**
- [ ] Click **Configure** next to "Sign In with Apple"
- [ ] Select your **Primary App ID** (the one from step 1.1)
- [ ] Add **Return URLs** if required by Supabase:
  - Format: `https://[your-project-ref].supabase.co/auth/v1/callback`
  - Replace `[your-project-ref]` with your Supabase project reference
- [ ] Click **Save** → **Continue** → **Register**

### 1.3 Create Private Key (if required)

- [ ] Navigate to **Keys** in Apple Developer Portal
- [ ] Click the **+** button to create a new key
- [ ] Enter a **Key Name** (e.g., "GoatApp Sign In with Apple Key")
- [ ] Check **Sign In with Apple**
- [ ] Click **Configure**
- [ ] Select your **Primary App ID** (from step 1.1)
- [ ] Click **Save** → **Continue** → **Register**
- [ ] **Download the key file** (`.p8` file) - ⚠️ **You can only download this once!**
- [ ] Note the **Key ID** displayed on the page

### 1.4 Gather Required Information

Before proceeding to Supabase, collect:

- [ ] **Team ID**: Found in top-right of Apple Developer Portal (e.g., `ABC123DEF4`)
- [ ] **Services ID** (Client ID): From step 1.2 (e.g., `com.yourcompany.goatapp.signin`)
- [ ] **Key ID**: From step 1.3 (e.g., `XYZ789ABC1`)
- [ ] **Private Key**: The `.p8` file downloaded in step 1.3
- [ ] **Bundle Identifier**: Your App ID from step 1.1 (e.g., `com.yourcompany.goatapp`)

---

## Step 2: Supabase Dashboard Configuration

### 2.1 Enable Apple Provider

- [ ] Go to your [Supabase Dashboard](https://app.supabase.com)
- [ ] Select your project
- [ ] Navigate to **Authentication** → **Providers**
- [ ] Find **Apple** in the list
- [ ] Toggle **Apple** to **Enabled**

### 2.2 Configure Apple Provider

Fill in the required fields:

- [ ] **Client ID (Services ID)**: Enter your Services ID from step 1.2
  - Example: `com.yourcompany.goatapp.signin`
- [ ] **Team ID**: Enter your Team ID from step 1.4
  - Example: `ABC123DEF4`
- [ ] **Key ID**: Enter your Key ID from step 1.4
  - Example: `XYZ789ABC1`
- [ ] **Private Key**: 
  - Open the `.p8` file downloaded in step 1.3
  - Copy the **entire contents** (including `-----BEGIN PRIVATE KEY-----` and `-----END PRIVATE KEY-----`)
  - Paste into the Private Key field
- [ ] **Bundle ID**: Enter your App ID (Bundle Identifier) from step 1.1
  - Example: `com.yourcompany.goatapp`

### 2.3 Save Configuration

- [ ] Click **Save** at the bottom of the Apple provider configuration
- [ ] Verify the provider shows as **Enabled** with a green checkmark

---

## Step 3: Xcode Project Configuration

### 3.1 Add Sign In with Apple Capability

- [ ] Open your project in Xcode
- [ ] Select your **GoatApp** target
- [ ] Go to the **Signing & Capabilities** tab
- [ ] Click **+ Capability**
- [ ] Search for and add **Sign In with Apple**
- [ ] Verify it appears in the capabilities list

### 3.2 Verify Bundle Identifier

- [ ] In the same **Signing & Capabilities** tab
- [ ] Verify **Bundle Identifier** matches your App ID from step 1.1
  - Example: `com.yourcompany.goatapp`
- [ ] If it doesn't match, update it to match your App ID

### 3.3 Update Code (Future Implementation)

When implementing Sign in with Apple in code:

- [ ] Import `AuthenticationServices` framework
- [ ] Use `SupabaseService` to call `signInWithApple()` method
- [ ] Handle authentication callbacks
- [ ] Test sign-in flow

---

## Step 4: Testing

### 4.1 Test Configuration

- [ ] Build and run your app in Xcode
- [ ] Navigate to Account → Cloud Sync
- [ ] Tap "Sign in to sync" (or your Apple sign-in button)
- [ ] Verify Apple sign-in sheet appears
- [ ] Complete sign-in flow
- [ ] Verify user is authenticated in Supabase

### 4.2 Verify in Supabase

- [ ] Go to **Authentication** → **Users** in Supabase Dashboard
- [ ] Verify a new user was created with Apple provider
- [ ] Check that user metadata includes Apple information

---

## Troubleshooting

### Common Issues

**"Invalid client" error:**
- Verify Services ID (Client ID) matches exactly in both Apple Developer and Supabase
- Ensure Services ID has "Sign In with Apple" enabled

**"Invalid redirect URI" error:**
- Check Return URLs in Services ID configuration
- Ensure URL matches Supabase callback format exactly

**"Invalid key" error:**
- Verify Private Key is copied completely (including headers)
- Check Key ID matches the key used
- Ensure key hasn't been revoked

**Capability not found in Xcode:**
- Ensure you're using Xcode 11+ (Sign in with Apple requires iOS 13+)
- Verify your Apple Developer account has access to the capability

**Bundle ID mismatch:**
- Ensure Xcode Bundle Identifier matches App ID exactly
- Check for typos or extra characters

---

## Additional Resources

- [Supabase Apple Auth Documentation](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [Apple Sign In with Apple Documentation](https://developer.apple.com/sign-in-with-apple/)
- [Supabase Auth Providers Guide](https://supabase.com/docs/guides/auth)

---

## Notes

- The Services ID (Client ID) is different from your App ID (Bundle Identifier)
- Private keys can only be downloaded once - store them securely
- Return URLs must match exactly between Apple Developer and Supabase
- Sign in with Apple requires iOS 13+ / macOS 10.15+
- Test on a real device for full Apple sign-in experience (simulator has limitations)

---

**Last Updated**: Check Supabase and Apple documentation for the latest requirements.

