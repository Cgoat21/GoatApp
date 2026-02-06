# Widget System Guide

## Overview

GoatApp has **3 widget types** that display facts from your app on the home screen.

---

## Widget Types

### 1. Fact of the Day Widget
- **Updates**: At midnight every day
- **Shows**: One fact per day (deterministic based on date)
- **Features**: 
  - Countdown timer showing time until next fact
  - Updates automatically at midnight
- **Use Case**: Daily inspiration, consistent fact each day

### 2. Liked Facts Widget
- **Updates**: When you like/unlike facts, or manually refresh
- **Shows**: Your liked facts with navigation
- **Features**:
  - Browse through liked facts with arrow buttons
  - Shows "X of Y" counter
  - Circular navigation (wraps around)
- **Use Case**: Quick access to your favorite facts

### 3. Random Facts Widget
- **Updates**: At user-configurable interval (default: 1 hour)
- **Shows**: Random fact from your fact database
- **Features**:
  - Customizable update interval
  - Shows when next update will occur
- **Use Case**: Discover new facts regularly

---

## How It Works

### Data Flow

```
Main App (GoatApp)
    ↓
FactManager
    ↓
Syncs to App Group (UserDefaults)
    ↓
Widget Extension reads from App Group
    ↓
Widget displays facts
```

### App Group Storage

All widget data is stored in **App Group** (`group.com.carson.goatapp`) using `UserDefaults`:

- `widget_facts` - All facts array
- `widget_fact_of_day` - Today's fact
- `widget_liked_facts` - Liked facts array
- `widget_liked_facts_index` - Current position in liked facts
- `widget_random_facts_interval` - Update interval in seconds
- `widget_appearance_*_background` - Per-widget background style
- `widget_appearance_*_accent` - Per-widget accent color
- `widget_appearance_*_showHeader` - Per-widget show header toggle
- `widget_appearance_*_textWeight` - Per-widget text weight

### Timeline Providers

Each widget has a **TimelineProvider** that:
1. **placeholder()** - Returns sample data for widget gallery
2. **getSnapshot()** - Returns current data for quick preview
3. **getTimeline()** - Returns timeline entries with update schedule

### Update Schedule

- **Fact of Day**: Updates at midnight (next day)
- **Liked Facts**: Updates every hour (checks for new likes)
- **Random Facts**: Updates at user-set interval (default: 1 hour)

---

## File Structure

```
Widget/
├── WidgetTypes.swift          # Shared entry & type definitions
├── WidgetDataStore.swift      # App Group data access
├── FactOfDayProvider.swift    # Timeline provider for Fact of Day
├── FactOfDayWidget.swift     # Widget view for Fact of Day
├── LikedFactsProvider.swift   # Timeline provider for Liked Facts
├── LikedFactsWidget.swift    # Widget view for Liked Facts
├── RandomFactsProvider.swift  # Timeline provider for Random Facts
├── RandomFactsWidget.swift   # Widget view for Random Facts
├── NavigateLikedFactsIntent.swift # App Intent for navigation
└── WidgetBundle.swift        # Registers all widgets
```

---

## How Each Widget Works

### Fact of the Day

1. **Fact Selection**: 
   - Uses day of year (1-365) to pick fact deterministically
   - Same fact shown all day
   - Changes at midnight

2. **Countdown**:
   - Calculates time until next midnight
   - Displays as "Xh Ym" or "Xm" format
   - Updates when widget refreshes (not live timer)

3. **Timeline**:
   - Single entry for today
   - Next update scheduled for midnight

### Liked Facts

1. **Data Source**:
   - Reads liked facts from App Group
   - Gets current index (which fact to show)

2. **Navigation**:
   - iOS 17+: Uses AppIntent buttons (chevron left/right)
   - iOS < 17: Uses deep links (`goatapp://widget/likedfacts/next`)
   - Saves new index to App Group
   - Reloads widget timeline

3. **Display**:
   - Shows current fact from liked facts array
   - Shows "X of Y" counter
   - Wraps around (last → first, first → last)

### Random Facts

1. **Fact Selection**:
   - Picks random fact from all facts
   - Different fact each update

2. **Interval**:
   - Default: 1 hour (3600 seconds)
   - User can change via `WidgetDataStore.saveRandomFactsInterval()`
   - Stored in App Group

3. **Timeline**:
   - Single entry with random fact
   - Next update after interval expires

---

## Configuration

### Widget Customization (in-app)

Each widget has its own customization card in **Profile > Widgets**:

**Fact of the Day**
- Background: Light Gray, Subtle, Medium, Mint, Indigo, Teal
- Accent color: Default, Mint, Blue, Purple, Orange
- Text style: Regular, Medium, Bold
- Show header: Toggle

**Random Facts**
- Update interval: 15 min, 30 min, 1 hour, 3 hours
- Same appearance options as Fact of the Day

Settings are stored in App Group and applied immediately to widgets.

### Setting Random Facts Interval (programmatic)

In your app code:
```swift
// Set to 30 minutes
WidgetDataStore.shared.saveRandomFactsInterval(1800)

// Set to 3 hours
WidgetDataStore.shared.saveRandomFactsInterval(10800)
```

### Syncing Liked Facts

Liked facts are automatically synced when:
- Facts are loaded
- User likes/unlikes a fact
- `FactManager.toggleLike()` is called

---

## Deep Links

Widgets can open the app via deep links:

- `goatapp://widget/likedfacts/next` - Navigate to next liked fact
- `goatapp://widget/likedfacts/previous` - Navigate to previous liked fact

Handled in `GoatAppApp.handleDeepLink()`

---

## Notes

- Widgets **cannot** run timers or update continuously
- Countdown is calculated statically (updates when widget refreshes)
- Navigation uses AppIntents (iOS 17+) or deep links (older iOS)
- All data must be in App Group (widgets can't access app memory)
- Timeline updates are scheduled, not instant

