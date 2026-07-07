# CreaDashboardApp (iPad)

SwiftUI iPad app for [CreaDashboard](https://github.com/crearec/CreaDashboard). Connects to the live API at `http://192.168.1.135:3080` with the same endpoints as the web dashboard.

## What's included

- 13 dashboard widgets (utilities, calendar, reminders, notes, restrictions)
- Live API data with 30-second polling and SSE (`/api/events`)
- Widget layout sync via `GET/PUT /api/layout` (shared with web)
- Drag-and-drop widget reordering
- Swift Charts line graphs, integration status badges
- iPad 3-column grid, Russian UI labels

## Requirements

- macOS with **Xcode 16+**
- iPad simulator or physical iPad (iOS 17+) on the same LAN as the CreaDashboard server
- CreaDashboard backend reachable at `http://192.168.1.135:3080`

## Open in Xcode

```bash
open /Users/crearec/Projects/CreaDashboardApp/CreaDashboardApp.xcodeproj
```

## Build and run

1. Open the project in Xcode
2. Select an **iPad** simulator or device
3. Ensure the device can reach `192.168.1.135:3080`
4. Press **⌘R** to build and run

## API configuration

Base URL is set in `CreaDashboardApp/Services/APIConfiguration.swift`:

```swift
static let baseURL = URL(string: "http://192.168.1.135:3080")!
```

HTTP is allowed via `Info.plist` ATS exceptions for LAN access.

**Local Network permission (required on iOS):** On first launch iOS will ask to allow local network access — tap **Allow**. If you previously denied it, enable it in **Settings → Privacy & Security → Local Network → CreaDashboard**.

## Project structure

```
CreaDashboardApp/
├── CreaDashboardApp.swift
├── Models/
├── Services/
│   ├── APIConfiguration.swift
│   ├── DashboardAPIClient.swift
│   ├── DashboardAPIService.swift
│   ├── DashboardEventService.swift
│   └── MockDashboardData.swift      # Previews only
├── ViewModels/
├── Views/
└── Info.plist                       # ATS for HTTP
```
