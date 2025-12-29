# 📱 Widget Setup Guide

This guide will help you set up the Random Fact widget for Home Screen and Lock Screen.

## ✅ What's Been Implemented

The widget system is fully implemented with:

- ✅ **RandomFactWidget**: Home Screen widget (Small, Medium) and Lock Screen widget (Rectangular)
- ✅ **WidgetFactLoader**: Loads and filters facts based on user interests
- ✅ **SharedStorage**: App Groups data sharing between app and widget
- ✅ **RandomFactProvider**: Timeline provider that updates every 30 minutes
- ✅ **Interest-based filtering**: Widget respects user's selected interests
- ✅ **Auto-refresh**: Widget timeline reloads when interests change

## 📋 Xcode Setup Steps

### Step 1: Verify Widget Extension Target

1. Open your project in Xcode
2. Check that `GoatAppWidget` target exists
3. If it doesn't exist:
   - **File → New → Target**
   - Choose **Widget Extension**
   - Name: `GoatAppWidget`
   - **UNCHECK** "Include Configuration Intent"
   - Click **Finish** → **Activate**

### Step 2: Configure App Groups (REQUIRED)

App Groups allow the main app and widget to share data.

#### Main App Target:
1. Click project icon → Select **GoatApp** target
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability** → **App Groups**
4. Add: `group.com.carson.goatapp`
5. ✅ Check the box

#### Widget Target:
1. Select **GoatAppWidget** target
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability** → **App Groups**
4. Add **SAME** identifier: `group.com.carson.goatapp`
5. ✅ Check the box

### Step 3: Add Files to Targets

#### Shared Files (Both Targets):
These files should be added to **BOTH** GoatApp and GoatAppWidget targets:

- `GoatApp/Shared/Models/FactJSONDTO.swift`
- `GoatApp/Shared/Models/FactItem.swift` (from `GoatApp/Views/Models.swift`)
- `GoatApp/Shared/Managers/SharedStorage.swift`
- `GoatApp/FactsData/*.json` (all JSON fact files)

**How to add:**
1. Select the file in Xcode
2. Open **File Inspector** (right panel)
3. Under **Target Membership**, check both:
   - ✅ GoatApp
   - ✅ GoatAppWidget

#### Widget-Only Files:
These files should be in **GoatAppWidget** target only:

- `GoatAppWidget/GoatAppWidget.swift`
- `GoatAppWidget/RandomFactProvider.swift`
- `GoatAppWidget/RandomFactEntry.swift`
- `GoatAppWidget/RandomFactWidgetView.swift`
- `GoatAppWidget/WidgetFactLoader.swift`
- `GoatAppWidget/SharedStorage.swift`
- `GoatAppWidget/TopicsCatalog.swift`

### Step 4: Verify Bundle Resources

Make sure the JSON fact files are included in the widget bundle:

1. Select `GoatApp/FactsData/` folder
2. Open **File Inspector**
3. Under **Target Membership**, check:
   - ✅ GoatAppWidget

### Step 5: Add URL Scheme (Optional - for deep linking)

To make the widget open the app when tapped:

1. Select **GoatApp** target
2. Go to **Info** tab
3. Expand **URL Types**
4. Click **+** to add new URL Type
5. Set:
   - **Identifier**: `com.carson.goatapp`
   - **URL Schemes**: `goatapp`

The widget will automatically open the app when tapped (no code needed).

## 🧪 Testing

### Test Widget in Simulator:

1. Build and run the app: **⌘R**
2. Add widget to Home Screen:
   - Long press on Home Screen
   - Tap **+** button
   - Search for "Random Fact"
   - Add widget
3. Verify widget shows a fact
4. Change interests in the app (Account → Manage Interests)
5. Widget should update within 30 minutes (or force refresh by removing and re-adding widget)

### Test Lock Screen Widget:

1. Lock your device
2. Long press on Lock Screen
3. Tap **Customize**
4. Tap Lock Screen area
5. Tap **+** to add widget
6. Find "Random Fact" in the list
7. Add it

## 🐛 Troubleshooting

### Widget shows "No facts available"

**Cause**: JSON files not included in widget bundle or App Groups not configured.

**Fix**:
1. Verify JSON files are in widget target membership
2. Check App Groups capability is enabled in both targets
3. Verify App Group ID matches: `group.com.carson.goatapp`

### Widget doesn't update when interests change

**Cause**: Widget timeline not reloading.

**Fix**:
1. Verify `WidgetCenter.shared.reloadAllTimelines()` is called in `AppState.setInterests()`
2. Check that `SharedStorage.saveSelectedInterests()` is working
3. Try removing and re-adding the widget

### Widget crashes on launch

**Cause**: Missing dependencies or incorrect target membership.

**Fix**:
1. Check all widget files are in GoatAppWidget target
2. Verify FactItem and FactJSONDTO are public and accessible
3. Check console logs for specific error messages

## 📝 Notes

- Widget updates every 30 minutes automatically
- Widget respects user's selected interests (or shows all facts if none selected)
- Widget avoids showing the same fact twice in a row
- Lock Screen widget is more compact (2 lines max)
- Home Screen widgets support Small and Medium sizes

## ✅ Acceptance Criteria Checklist

- [x] Widget appears in widget gallery
- [x] Shows random fact from bundled JSON
- [x] Updates periodically (every 30 min)
- [x] Respects user interests
- [x] Tapping opens app
- [x] Does not crash if interests are empty
- [x] Supports Lock Screen widget
- [x] Avoids repeating facts immediately

