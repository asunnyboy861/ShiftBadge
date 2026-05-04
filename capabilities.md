# Capabilities Configuration

## Analysis
Based on operation guide analysis:
- Calendar sync (EventKit) — detected from "iOS日历同步"
- Notifications — detected from "班次提醒", "通知"
- Widget — detected from "Widget小组件"
- Apple Watch — detected from "Apple Watch"
- In-App Purchase — detected from "一次性买断定价", "订阅"
- No iCloud required initially (local-first, zero accounts)
- No HealthKit needed
- No Camera/Photo Library needed
- No Location Services needed

## Auto-Configured Capabilities
| Capability | Status | Method |
|------------|--------|--------|
| EventKit | ✅ Will configure in Info.plist | NSCalendarsUsageDescription |
| UserNotifications | ✅ Code-level | Import + request |
| StoreKit 2 | ✅ Code-level | Import StoreKit |
| WidgetKit | ✅ Will add Widget target | Xcode target |
| WatchKit | ✅ Will add Watch target | Xcode target |

## Manual Configuration Required
| Capability | Status | Steps |
|------------|--------|-------|
| Widget Extension | ⏳ Phase 2 | Add Widget Extension target in Xcode |
| Watch App | ⏳ Phase 2 | Add Watch App target in Xcode |

## No Configuration Needed
- iCloud / CloudKit (local-first, no sync in MVP)
- HealthKit (not health app)
- Camera / Photo Library (no photo features)
- Location Services (no location features)
- Siri (not in MVP)
- Background Modes (not needed for MVP)
- Sign in with Apple (no accounts)

## Verification
- Build succeeded after configuration: ⏳ Pending
- All entitlements correct: ⏳ Pending
