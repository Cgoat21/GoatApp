# 📱 Widget Types Guide

This document describes all available widget types in GoatApp.

## Available Widget Types

### 1. Random Fact Widget
**Display Name**: "Random Fact"  
**Description**: "Learn something new every time you unlock your phone."

- Updates every 30 minutes
- Shows random facts from all topics (or filtered by interests)
- Avoids showing the same fact twice in a row

**Supported Sizes**:
- Small (Home Screen)
- Medium (Home Screen)
- Rectangular (Lock Screen)
- Inline (Lock Screen) - Shows "Did you know • [fact text]"
- Circular (Lock Screen) - Shows emoji + topic abbreviation

---

### 2. Daily Fact Widget
**Display Name**: "Fact of the Day"  
**Description**: "Get a new fact every day at midnight."

- Updates once per day at midnight
- Same fact shown throughout the day (deterministic)
- Perfect for users who want consistency

**Supported Sizes**:
- Small (Home Screen)
- Medium (Home Screen)
- Rectangular (Lock Screen)
- Inline (Lock Screen)
- Circular (Lock Screen)

---

### 3. Topic-Specific Widget
**Display Name**: "Topic Fact"  
**Description**: "Shows facts from a specific topic you choose."

- User selects a topic when adding the widget
- Only shows facts from that topic
- Updates every 30 minutes
- Example: "Science Fact", "History Fact", etc.

**Configuration**:
- When adding the widget, user can choose from all available topics
- Popular topics (Science, Space, Animals, History, Money) are suggested first

**Supported Sizes**:
- Small (Home Screen)
- Medium (Home Screen)
- Rectangular (Lock Screen)
- Inline (Lock Screen)
- Circular (Lock Screen)

---

### 4. Quote-Only Widget
**Display Name**: "Daily Quote"  
**Description**: "Inspirational quotes and philosophical thoughts."

- Only shows facts from motivation, philosophy, and religion-belief topics
- Clean, minimal typography with serif font
- Quote-style formatting with quotation marks
- Updates every 30 minutes

**Supported Sizes**:
- Small (Home Screen) - Quote with quotation mark
- Medium (Home Screen) - Larger quote with attribution dash
- Rectangular (Lock Screen) - Compact quote
- Inline (Lock Screen)
- Circular (Lock Screen)

---

## Lock Screen Compact Widgets

### Inline Widget
- Shows: "Did you know • [fact text]"
- Single line, truncated if too long
- Perfect for minimal Lock Screen setups

### Circular Widget
- Shows: Emoji + Topic abbreviation
- Emoji based on topic (🔬 for Science, 🚀 for Space, etc.)
- Topic name abbreviated to 4 characters
- Great for visual variety

---

## Architecture

All widgets use a shared protocol `WidgetFactProviding`:

```swift
protocol WidgetFactProviding {
    func loadFact(topicID: String?) -> FactItem?
}
```

This allows:
- Code reuse across widget types
- Consistent filtering logic
- Shared interest-based filtering
- Easy to add new widget types

---

## How to Add Widgets

### Home Screen:
1. Long press on Home Screen
2. Tap **+** button
3. Search for widget name (e.g., "Random Fact")
4. Select size and add

### Lock Screen:
1. Lock your device
2. Long press on Lock Screen
3. Tap **Customize**
4. Tap Lock Screen area
5. Tap **+** to add widget
6. Find widget in list and add

### Topic-Specific Widget:
1. Add "Topic Fact" widget
2. Long press the widget
3. Tap **Edit Widget**
4. Select a topic from the list
5. Done!

---

## Technical Details

### Update Frequencies:
- **Random Fact**: Every 30 minutes
- **Daily Fact**: Once per day (midnight)
- **Topic-Specific**: Every 30 minutes
- **Quote-Only**: Every 30 minutes

### Data Sources:
- All widgets use bundled JSON fact files
- Facts are filtered by user's selected interests (if any)
- Empty interests = show all topics
- Widgets share data via App Groups

### Performance:
- Widgets use cached/shared data
- Timeline entries are pre-generated
- Fast rendering with SwiftUI
- Respects Apple's widget constraints

---

## Troubleshooting

### Widget shows "No facts available"
- Check that JSON files are included in widget bundle
- Verify App Groups are configured
- Ensure user has selected interests (or leave empty for all topics)

### Topic-Specific widget not showing selected topic
- Long press widget → Edit Widget
- Verify topic is selected
- Try removing and re-adding widget

### Widget not updating
- Widgets update on their schedule (30 min or daily)
- Force refresh by removing and re-adding widget
- Check that timeline provider is working correctly

