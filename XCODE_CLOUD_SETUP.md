# Xcode Cloud Setup for GoatApp

Follow these steps in order to get TestFlight builds working.

---

## Step 1: Push Your Code to GitHub

Your code must be on GitHub before Xcode Cloud can build it. Run these in **Terminal.app** (not Cursor):

```bash
cd /Users/carson/Desktop/Desktop/Apps/GoatApp
git push -u origin main
```

### If push asks for credentials

**Username:** `Cgoat21`

**Password:** Use a **Personal Access Token** (not your GitHub password):

1. Go to https://github.com/settings/tokens
2. Click **Generate new token (classic)**
3. Name: `Xcode Cloud`
4. Expiration: 90 days (or No expiration)
5. Scopes: check **repo** (full control)
6. Generate, copy the token
7. When `git push` asks for password, paste the token (it won't show as you type)

### Verify push

Open https://github.com/Cgoat21/GoatApp — you should see your project files.

---

## Step 2: Grant Xcode Cloud Access to External Repos

When Xcode shows "Grant Access to Your Source Code" for **pointfreeco** and **RevenueCat**:

### For each repo (pointfreeco/xctest-dynamic-overlay, RevenueCat/purchases-ios-spm):

1. Click the **"Grant Access..."** button next to it
2. A browser opens to GitHub
3. Sign in to GitHub if prompted
4. You may see one of these:
   - **"Request"** — Click it. This notifies the org; for public repos access is often auto-granted
   - **"Grant"** or **"Approve"** — Click it
   - **Install/Configure** — Choose "Only select repositories" and add `Cgoat21/GoatApp`, or "All repositories"
5. Return to Xcode and click **Next**

### Direct URL (if the dialog does not open a browser)

1. Open https://github.com/settings/installations
2. Find **Xcode Cloud** or **Apple**
3. Click **Configure**
4. Ensure **Cgoat21** has access and **Cgoat21/GoatApp** is selected

---

## Step 3: Connect Workflow in App Store Connect

1. App Store Connect → Your App → **TestFlight**
2. Under Xcode Cloud, create or edit a workflow
3. Source: **GitHub**
4. Repository: **Cgoat21/GoatApp**
5. Branch: **main**
6. Scheme: **GoatApp**

---

## If "Grant Access" for pointfreeco Still Fails

pointfreeco is a third-party org. If **Request** does not work, use this fork workaround:

### Create forks (one-time)

On GitHub, fork these to your account (Cgoat21):

**Required for fork workaround:**
- https://github.com/pointfreeco/xctest-dynamic-overlay → **Cgoat21/xctest-dynamic-overlay**
- https://github.com/pointfreeco/swift-clocks → **Cgoat21/swift-clocks**
- https://github.com/pointfreeco/swift-concurrency-extras → **Cgoat21/swift-concurrency-extras**
- https://github.com/supabase/supabase-swift → **Cgoat21/supabase-swift**
- https://github.com/RevenueCat/purchases-ios-spm → **Cgoat21/purchases-ios-spm**

For each: Open repo URL → **Fork** (top right) → Create fork

### Update your supabase-swift fork

In **Cgoat21/supabase-swift**, edit `Package.swift`. Change these lines:

```
# FROM (pointfreeco):
.package(url: "https://github.com/pointfreeco/swift-clocks", from: "1.0.0"),
.package(url: "https://github.com/pointfreeco/swift-concurrency-extras", from: "1.1.0"),
.package(url: "https://github.com/pointfreeco/xctest-dynamic-overlay", from: "1.2.2"),

# TO (your forks):
.package(url: "https://github.com/Cgoat21/swift-clocks", from: "1.0.0"),
.package(url: "https://github.com/Cgoat21/swift-concurrency-extras", from: "1.1.0"),
.package(url: "https://github.com/Cgoat21/xctest-dynamic-overlay", from: "1.2.2"),
```

You must fork **swift-clocks**, **swift-concurrency-extras**, and **xctest-dynamic-overlay** to Cgoat21 as well (no edits needed in those forks).

### Update project to use your forks

```bash
./scripts/use-forked-packages.sh
```

This updates the project to use Cgoat21/supabase-swift and Cgoat21/purchases-ios-spm. Xcode Cloud will only need access to Cgoat21 repos.

---

## Checklist

- [ ] Code pushed to https://github.com/Cgoat21/GoatApp
- [ ] Xcode Cloud granted access to Cgoat21/GoatApp (green checkmark)
- [ ] pointfreeco and RevenueCat access granted or using forks
- [ ] Workflow configured in App Store Connect with GoatApp scheme
