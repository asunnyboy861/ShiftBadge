# ShiftBadge - iOS Development Guide

## Executive Summary

**ShiftBadge** is a premium shift calendar app purpose-built for law enforcement officers, firefighters, EMS workers, and all first responders. Unlike generic shift apps or enterprise scheduling software, ShiftBadge combines the identity pride of "the badge" with powerful, privacy-first shift management — all data stays on-device with zero accounts required.

**Product Vision**: Become the #1 trusted shift management tool for first responders by delivering a native iOS experience that understands the unique demands of rotating shifts, cross-midnight tours, court appearances, overtime tracking, and FLSA 7(k) compliance.

**Key Differentiators**:
1. **FLSA 7(k) Overtime Compliance Tracking** — No personal app on the App Store offers this. Enterprise solutions charge $99-$349/month.
2. **100% Local Data + Zero Accounts** — No servers, no sign-ups, no data leaks. Critical for law enforcement privacy.
3. **One-Time Purchase Option** — Competitors force subscriptions. ShiftBadge offers a lifetime unlock alongside monthly/yearly plans.
4. **Cross-Midnight Shift Handling** — Overnight shifts display correctly across both calendar days, a persistent failure in competing apps.
5. **First Responder Identity Design** — Built for badge-wearers, not generic shift workers. Every design choice reflects professional pride.

**Target Audience**: US-based police officers, sheriff's deputies, state troopers, firefighters, paramedics, EMTs, dispatchers, and corrections officers working rotating shifts.

**Target Market**: United States (primary), with international English-speaking markets as secondary.

## Competitive Analysis

| App | Strengths | Weaknesses | Our Advantage |
|-----|-----------|------------|---------------|
| **CopApp** (4.9, 2.7K ratings) | First-mover, police-specific, simple | Outdated UI (iOS 11 min), no overtime tracking, no cross-midnight, no time-off balances, subscription-only | Modern SwiftUI, FLSA 7(k), cross-midnight, time-off tracking, one-time purchase |
| **Spoke (Shift Days)** (4.5, 3.9K ratings) | iCloud sync, widget, share schedule, polished UI | Generic shift app (not first-responder focused), max 2 shifts/day, subscription-only ($2.99/mo), no overtime/FLSA | First-responder identity, FLSA 7(k), unlimited shifts, one-time purchase |
| **Shift Calendar Planner** (4.0, 6 ratings) | Payment tracking, calendar sync, widgets | Very new/few ratings, not first-responder focused, subscription-only, no FLSA | Established niche focus, FLSA 7(k), local data privacy, one-time purchase |
| **Supershift** (4.5) | Good rotation engine, clean UI | Generic shift app, no law enforcement features, no overtime, no FLSA | FLSA 7(k), court tracking, first-responder design, local data |
| **ShiftGuard** (Enterprise) | Full FLSA 7(k), department-level features | $99-$349/month, requires department purchase, no individual option | Individual FLSA 7(k) at personal price, no department required |
| **Hero Schedule** (Enterprise) | Department scheduling, affordable ($6/user/mo) | Requires department adoption, no individual use | Individual-first, zero coordination needed, one-time purchase |

## Apple Design Guidelines Compliance

- **Navigation**: Tab-based navigation with clear hierarchy (Calendar, Shifts, Overtime, Time Off, Settings)
- **Color System**: Use semantic colors with dark mode support; shift types use distinct, accessible colors
- **Typography**: SF Pro system font; Dynamic Type support for accessibility
- **Haptics**: Subtle haptic feedback on shift creation, pattern application, and overtime logging
- **Widgets**: WidgetKit for Home Screen and Lock Screen shift previews (static and interactive)
- **Apple Watch**: Complication showing next shift; glanceable shift details
- **Privacy**: No data collection, no analytics, no accounts — aligns with Apple's privacy-first philosophy
- **Accessibility**: VoiceOver labels on all shift cells, calendar views, and controls; Dynamic Type throughout
- **iPad**: Adaptive layout with sidebar navigation; calendar grid expands to use full screen width

## Technical Architecture

- **Language**: Swift 5.9+
- **Framework**: SwiftUI (primary), UIKit (PDF export via UIPrintPageRenderer)
- **Data**: SwiftData (local persistence, no CloudKit by default)
- **Calendar Integration**: EventKit for iOS Calendar read/write sync
- **Widgets**: WidgetKit (Home Screen + Lock Screen + Live Activities)
- **Watch**: WatchKit + SwiftUI (Watch App target)
- **Notifications**: UserNotifications (shift reminders, court date alerts)
- **Charts**: Swift Charts (overtime and time-off visualizations)
- **In-App Purchase**: StoreKit 2 (subscription + lifetime purchase)
- **Export**: UIKit PDFRenderer (PDF shift reports)
- **Sharing**: CloudKit (optional, for partner/family sharing in Phase 2)

## Module Structure

```
ShiftBadge/
├── ShiftBadgeApp.swift
├── Views/
│   ├── Calendar/
│   │   ├── CalendarView.swift
│   │   ├── CalendarDayCell.swift
│   │   ├── CalendarWeekView.swift
│   │   └── ShiftDetailView.swift
│   ├── Patterns/
│   │   ├── PatternListView.swift
│   │   ├── PatternEditorView.swift
│   │   └── PatternDayRow.swift
│   ├── Overtime/
│   │   ├── OvertimeListView.swift
│   │   ├── OvertimeEntryView.swift
│   │   ├── FLSACalculatorView.swift
│   │   └── OvertimeChartView.swift
│   ├── TimeOff/
│   │   ├── TimeOffBalanceView.swift
│   │   ├── TimeOffEntryView.swift
│   │   └── TimeOffChartView.swift
│   ├── Court/
│   │   ├── CourtListView.swift
│   │   └── CourtEntryView.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   ├── ContactSupportView.swift
│   │   ├── PaywallView.swift
│   │   └── CalendarSyncView.swift
│   └── Components/
│       ├── ShiftTypeBadge.swift
│       ├── ColorPickerSheet.swift
│       └── TimePickerSheet.swift
├── ViewModels/
│   ├── CalendarViewModel.swift
│   ├── PatternViewModel.swift
│   ├── OvertimeViewModel.swift
│   ├── TimeOffViewModel.swift
│   ├── CourtViewModel.swift
│   └── PurchaseViewModel.swift
├── Models/
│   ├── Shift.swift
│   ├── ShiftPattern.swift
│   ├── PatternDay.swift
│   ├── OvertimeRecord.swift
│   ├── TimeOffBalance.swift
│   └── ShiftType.swift
├── Services/
│   ├── ShiftPatternEngine.swift
│   ├── FLSACalculator.swift
│   ├── CalendarSyncService.swift
│   ├── NotificationService.swift
│   ├── PDFExportService.swift
│   └── PurchaseManager.swift
├── Extensions/
│   ├── Color+Hex.swift
│   ├── Date+Shift.swift
│   └── DateComponents+Time.swift
├── Resources/
│   └── Assets.xcassets/
├── ShiftBadgeWidget/
│   ├── ShiftBadgeWidget.swift
│   └── ShiftBadgeWidgetBundle.swift
└── ShiftBadgeWatch/
    ├── ShiftBadgeWatchApp.swift
    └── WatchShiftView.swift
```

## Implementation Flow

1. **Core Data Models** — Define SwiftData models (Shift, ShiftPattern, PatternDay, OvertimeRecord, TimeOffBalance, ShiftType enum)
2. **Shift Pattern Engine** — Build rotation generation algorithm with cross-midnight support
3. **Calendar View** — Month/week/day calendar with shift overlays and color coding
4. **Pattern Management** — Create, edit, apply rotation patterns to calendar
5. **Shift Detail & Editing** — Tap-to-edit shifts, custom labels, notes, overtime flag
6. **Overtime Tracking** — Log overtime hours, FLSA 7(k) period tracking, threshold alerts
7. **Time-Off Balances** — Vacation/sick/personal/comp time tracking with carryover
8. **Court Appearance Tracking** — Court dates with conflict detection against regular shifts
9. **Calendar Sync** — EventKit integration for iOS Calendar bidirectional sync
10. **Notifications** — Shift reminders, court date alerts, FLSA threshold warnings
11. **Widget** — Home Screen and Lock Screen widgets showing next shift
12. **Apple Watch** — Complication and glance view for quick shift lookup
13. **IAP & Paywall** — StoreKit 2 with subscription + lifetime purchase
14. **PDF Export** — Generate shift reports for payroll/records
15. **Settings & Policy** — App settings, contact support, privacy policy links
16. **iPad Adaptation** — Sidebar navigation, expanded calendar grid

## UI/UX Design Specifications

- **Color Scheme**: 
  - Primary: Navy Blue (#1B3A5C) — authority, trust, law enforcement
  - Accent: Gold (#D4AF37) — badge, honor, distinction
  - Background: System backgrounds (automatic dark mode)
  - Shift Colors: Day=#4A90D9, Night=#5C6BC0, Swing=#FF8F00, Off=#9E9E9E, Court=#E53935, OT=#FF6D00, Vacation=#66BB6A, Sick=#AB47BC, Training=#26A69A, Detail=#8D6E63, Kelly=#78909C, Comp=#EC407A, Personal=#FFA726, Custom=#607D8B

- **Typography**: 
  - Headings: SF Pro Display, Bold, 28pt (calendar month), 22pt (section headers)
  - Body: SF Pro Text, Regular, 17pt (shift details), 15pt (notes)
  - Captions: SF Pro Text, Medium, 13pt (shift type badges), 11pt (time labels)
  - Dynamic Type: Fully supported across all views

- **Layout**:
  - Calendar grid: 7-column grid with day cells showing shift color bar + type abbreviation
  - Tab bar: 5 tabs — Calendar, Patterns, Overtime, Time Off, Settings
  - Navigation: Stack-based within each tab; sheet modals for creation/editing
  - iPad: Sidebar tab navigation with detail pane; max content width 720pt for scrollable content
  - Safe areas respected; content extends edge-to-edge with scroll edge effect

- **Animations**:
  - Shift creation: Scale-in with spring animation
  - Pattern application: Progress indicator with smooth calendar updates
  - Tab transitions: Cross-dissolve
  - Delete: Slide-left with fade
  - Overtime chart: Animated bar growth

- **Haptics**:
  - Light impact: Shift tap, type selection
  - Medium impact: Pattern apply, overtime log
  - Notification: FLSA threshold warning

## Code Generation Rules

- Use SwiftUI for all views; UIKit only for PDF export
- SwiftData for all data persistence; no CoreData
- MVVM pattern with @Observable ViewModels
- All model attributes must be optional or have default values
- No force unwraps; use guard let and optional chaining
- SF Symbols for all icons; no custom icon assets except app icon
- Semantic colors with Color extension for hex support
- No third-party dependencies; pure Apple frameworks
- Localized strings in English (US) as primary
- No code comments unless explicitly requested
- Single responsibility per file; high cohesion, low coupling

## Build & Deployment Checklist

- [ ] Xcode project configured with bundle ID com.zzoutuo.ShiftBadge
- [ ] Deployment target set to iOS 17.0
- [ ] Swift Language Version 5.0+
- [ ] App Icon generated and added to Asset Catalog
- [ ] Capabilities configured (EventKit, Notifications, WidgetKit, WatchKit, StoreKit)
- [ ] Build succeeds on iPhone simulator
- [ ] Build succeeds on iPad simulator
- [ ] App launches and core features work on iPhone XS Max simulator
- [ ] App launches and iPad layout correct on iPad Pro 13-inch (M4) simulator
- [ ] No memory leaks in Instruments
- [ ] VoiceOver navigation works on all screens
- [ ] Dynamic Type renders correctly at all sizes
- [ ] Dark mode renders correctly on all screens
- [ ] Pushed to GitHub repository
- [ ] Policy pages deployed to GitHub Pages
- [ ] App Store Connect metadata prepared (keytext.md)
- [ ] Screenshots captured for App Store
