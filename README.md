# Braver Search

A Safari extension that automatically redirects searches to Brave Search, providing a more private search experience.

> **Disclaimer**: Braver Search is an independent Safari extension and is not affiliated with, endorsed by, or connected to Brave Software Inc. This is a third-party tool created to enhance the user experience of [Brave Search](https://search.brave.com) within Safari, which is a trademark of Brave Software Inc.

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-Support-yellow.svg?style=flat&logo=buy-me-a-coffee)](https://www.buymeacoffee.com/brendenbishop)
[![App Store](https://img.shields.io/badge/Download%20on%20the-App%20Store-blue.svg?style=flat&logo=app-store&logoColor=white)](https://apps.apple.com/us/app/braver-search/id6740840706)
![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20macOS-lightgrey.svg?style=flat)
![License](https://img.shields.io/badge/license-MIT%20with%20Commons%20Clause-green.svg?style=flat)

## About Brave Search

This extension redirects your searches to [Brave Search](https://search.brave.com), a privacy-respecting search engine created by [Brave Software Inc](https://brave.com). Brave Search offers:
- Independent search results
- Privacy-first approach
- No tracking or profiling
- Transparent ranking
- Community-powered features

Learn more about Brave Search:
- [About Brave Search](https://brave.com/search/)
- [Brave Search Blog](https://brave.com/search/blog/)
- [Brave Search Help Center](https://support.brave.com/search)

## Support the Project
- [![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-Support-yellow.svg?style=flat&logo=buy-me-a-coffee)](https://www.buymeacoffee.com/brendenbishop)
- [![App Store](https://img.shields.io/badge/Download%20on%20the-App%20Store-blue.svg?style=flat&logo=app-store&logoColor=white)](https://apps.apple.com/us/app/braver-search/id6740840706)
- ⭐ Star this repository
- 🐛 Report bugs and contribute fixes

## Project Structure

```
Braver Search/
├── iOS (App)/               # iOS host app
├── iOS (Extension)/         # iOS extension-specific code
├── macOS (App)/            # macOS host app
├── macOS (Extension)/      # macOS extension-specific code
├── Shared (App)/           # Shared app code
└── Shared (Extension)/     # Shared extension code and resources
    ├── Resources/
    │   ├── popup.html      # Extension popup UI
    │   ├── popup.css       # Popup styling
    │   ├── popup.js        # Popup functionality
    │   └── background.js   # Core extension functionality
    └── SafariWebExtensionHandler.swift  # Native bridge
```

## Components

### Extension Core (`background.js`)
- Monitors web navigation events
- Intercepts search queries from Safari's default search engine
- Redirects to Brave Search when enabled
- Uses `browser.storage.local` for state management

### Popup Interface
- **HTML (`popup.html`)**: Simple UI with toggle switch and status indicator
- **CSS (`popup.css`)**: Modern styling with system-native appearance
- **JavaScript (`popup.js`)**: Handles user interactions and state management

### Native Integration
- **SafariWebExtensionHandler**: Manages extension state and Safari integration
- Supports both iOS and macOS platforms
- Uses UserDefaults for persistent storage
- For analytics, the app and extension share a single anonymous ID through the app group container

## How It Works

1. **State Management**
   - Extension state (enabled/disabled) stored in `browser.storage.local`
   - Persists across browser sessions
   - Syncs between popup and background script

2. **Search Redirection**
   - Background script monitors navigation events
   - Detects search queries in URLs
   - When enabled, redirects to Brave Search with the same query

3. **User Interface**
   - Toggle switch to enable/disable redirection
   - Visual indicators for current state
   - Instant feedback on state changes

## Development

### PostHog Analytics

Braver Search now supports a minimal PostHog integration designed for anonymous usage analytics only.

Setup:
- Copy `Braver Search/Config/AnalyticsSecrets.xcconfig.example` to `Braver Search/Config/AnalyticsSecrets.xcconfig`.
- Set `POSTHOG_API_KEY` in that local file to your PostHog project key.
- Leave `POSTHOG_HOST` as `https:$(FORWARD_SLASH)$(FORWARD_SLASH)us.i.posthog.com` unless you use EU Cloud or a self-hosted PostHog instance.
- `AnalyticsSecrets.xcconfig` is gitignored. Xcode injects those values into the app and extension `Info.plist` files at build time.

Events:
- `first_app_open`: fired once per local install footprint the first time the host app launches
- `app_opened`: fired when the iOS or macOS host app launches
- `setup_guide_opened`: fired when the user opens the iOS setup guide
- `setup_video_autoplay_started`: fired when the iOS setup video starts autoplaying
- `setup_video_play_tapped`: fired when the user taps play on the iOS setup video
- `setup_video_pause_tapped`: fired when the user taps pause on the iOS setup video
- `setup_video_restart_tapped`: fired when the user restarts the iOS setup video
- `extension_activated`: fired once when the Safari extension background runtime first starts
- `extension_popup_opened`: fired when the user opens the Safari extension popup
- `redirect_setting_changed`: fired when the user toggles Braver Search on or off from the Safari extension popup
- `search_redirected`: fired only after a Safari search was successfully redirected to Brave Search

Exactly what is tracked:
- `first_app_open`
  - Purpose: approximate installs / first-time activations on a device
  - Fired from the host app once per local install footprint
  - Code: [iOS host app](./Braver%20Search/iOS%20%28App%29/AppDelegate.swift#L124-L143), [macOS host app](./Braver%20Search/macOS%20%28App%29/AppDelegate.swift#L124-L141)
- `app_opened`
  - Purpose: count raw host app opens
  - Fired every time the host app launches
  - Code: [iOS host app](./Braver%20Search/iOS%20%28App%29/AppDelegate.swift#L140-L143), [macOS host app](./Braver%20Search/macOS%20%28App%29/AppDelegate.swift#L138-L141)
- `redirect_setting_changed`
  - Purpose: count enable / disable state changes
  - Fired when the extension storage state changes in Safari
  - Extra properties sent: `enabled`, `surface`
  - Code: [Safari background listener](./Braver%20Search/Shared%20%28Extension%29/Resources/background.js#L70-L87)
- `setup_guide_opened`
  - Purpose: count users who open the iOS Safari setup instructions
  - Extra properties sent: `surface`, `extension_runtime_seen`
- `setup_video_autoplay_started`, `setup_video_play_tapped`, `setup_video_pause_tapped`, `setup_video_restart_tapped`
  - Purpose: measure whether the video-led Safari setup flow is being seen and used
  - Extra properties sent: `surface`, `video`
  - Code: [iOS setup video](./Braver%20Search/iOS%20%28App%29/SetupVideoView.swift)
- `extension_activated`
  - Purpose: approximate users whose Safari extension runtime has actually loaded
  - Fired once from Safari extension storage when the background runtime starts
  - Extra properties sent: `surface`
- `extension_popup_opened`
  - Purpose: count users who can open Braver Search from Safari's extension menu
  - Extra properties sent: `surface`
- `search_redirected`
  - Purpose: count successful Braver Search redirects
  - Fired from the Safari extension after `tabs.update(...)` succeeds
  - Extra properties sent: `surface`
  - Code: [Safari background redirect flow](./Braver%20Search/Shared%20%28Extension%29/Resources/background.js#L162-L174)

Exactly what is not tracked:
- No search query text
- No full URL or referrer
- No email, name, account ID, or device advertising ID
- No cookies or localStorage are used for analytics identity outside the app-group UUID
- No custom person properties are sent

Anonymous identity:
- A random UUID is generated once and stored locally in the shared app group as `analyticsAnonymousID`.
- That UUID is sent as PostHog `distinct_id`.
- Inference from PostHog's capture API docs: unique anonymous users come from your stable `distinct_id`, not from IP address or geolocation.
- Code: [iOS host app identity setup](./Braver%20Search/iOS%20%28App%29/AppDelegate.swift#L57-L121), [macOS host app identity setup](./Braver%20Search/macOS%20%28App%29/AppDelegate.swift#L57-L121), [Safari extension sender](./Braver%20Search/Shared%20%28Extension%29/SafariWebExtensionHandler.swift#L28-L144)

Minimum data configuration:
- Braver Search sends only `distinct_id`, event name, and a few coarse properties needed for aggregate counts: `platform`, `source`, `app_version`, `enabled`, `surface`, and setup status booleans.
- Braver Search also sends `$process_person_profile: false` so these events stay anonymous and do not create person profiles.
- PostHog Cloud may still enrich events with IP-derived GeoIP properties by default on the server side.
- If you want the least possible data collection, disable the GeoIP plugin in your PostHog project so country/city/region data are not added server-side.

Actual payloads sent by Braver Search:
- `first_app_open`
```json
{
  "api_key": "phc_...",
  "event": "first_app_open",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios | macos",
    "source": "host_app",
    "app_version": "1.1"
  }
}
```
- `app_opened`
```json
{
  "api_key": "phc_...",
  "event": "app_opened",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios | macos",
    "source": "host_app",
    "app_version": "1.1"
  }
}
```
- `redirect_setting_changed`
```json
{
  "api_key": "phc_...",
  "event": "redirect_setting_changed",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios | macos",
    "source": "safari_extension",
    "app_version": "1.1",
    "enabled": true,
    "surface": "extension_storage"
  }
}
```
- `setup_guide_opened`
```json
{
  "api_key": "phc_...",
  "event": "setup_guide_opened",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios",
    "source": "host_app",
    "app_version": "1.1",
    "surface": "ios_app",
    "extension_runtime_seen": false
  }
}
```
- `setup_video_play_tapped`
```json
{
  "api_key": "phc_...",
  "event": "setup_video_play_tapped",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios",
    "source": "host_app",
    "app_version": "1.1",
    "surface": "ios_app",
    "video": "braver_search_setup"
  }
}
```
- `extension_activated`
```json
{
  "api_key": "phc_...",
  "event": "extension_activated",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios | macos",
    "source": "safari_extension",
    "app_version": "1.1",
    "surface": "background_runtime"
  }
}
```
- `extension_popup_opened`
```json
{
  "api_key": "phc_...",
  "event": "extension_popup_opened",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios | macos",
    "source": "safari_extension",
    "app_version": "1.1",
    "surface": "extension_popup"
  }
}
```
- `search_redirected`
```json
{
  "api_key": "phc_...",
  "event": "search_redirected",
  "properties": {
    "distinct_id": "LOCAL_RANDOM_UUID",
    "$process_person_profile": false,
    "platform": "ios | macos",
    "source": "safari_extension",
    "app_version": "1.1",
    "surface": "background_redirect"
  }
}
```

Fields added by PostHog on ingest:
- PostHog will add its own envelope fields such as `created_at`, `uuid`, `team_id`, and normalized `timestamp`.
- PostHog may also mirror `distinct_id` at the top level of the stored event.
- Those are not extra fields sent by Braver Search.

Privacy:
- A random UUID is generated once and stored locally in the shared app group as the anonymous PostHog `distinct_id`.
- No search query, URL, referrer, IP-derived user property, email, name, or account identifier is sent by the app.
- The search event contains only coarse metadata needed for counting, such as platform, source surface, and app version.
- Analytics calls are fire-and-forget and are not awaited inside the redirect flow.

### Contributing
We welcome contributions! Here's how you can help:
- Fork the repository
- Create a feature branch
- Submit pull requests
- Report bugs via issues
- Improve documentation
- Share feedback and suggestions

### Prerequisites
- Xcode 15+
- iOS 17.0+ / macOS 14.0+
- Safari 17.0+

### Building
1. Clone the repository
2. Open `Braver Search.xcodeproj` in Xcode
3. Select target platform (iOS/macOS)
4. Build and run

## Deployment

### Access recovery regression checks

The app and Safari extension share `Shared (Access)/AccessStore.swift` and
`AccessPolicy.swift`. Both can recover legacy first-use evidence; the extension
also attempts a non-interactive, verified app-acquisition lookup. Missing
acquisition evidence gets one persisted 14-day verification window. A confirmed
new acquisition, expired trial, or revoked purchase does not receive that window.
The window is distinct from the StoreKit trial and does not restart on relaunch.
Authentication through Restore Purchases remains an explicit user action.

Run JavaScript tests with `npm test -- --runInBand`, policy checks on macOS with
`bash scripts/test-access.sh`, and native tests with the existing iOS/macOS schemes.
`AccessStoreTests` covers extension-first migration, verification-window persistence
and expiry, verified cache repair, StoreKit restoration, and refunds.

On a dedicated iPhone simulator, the `Braver Search Recovery UI (iOS)` scheme
checks recovery controls and a real local StoreKit trial purchase followed by the
Safari setup guide. These purchases use Xcode's test store and do not charge an
Apple account:

```sh
xcodebuild test -project 'Braver Search/Braver Search.xcodeproj' \
  -scheme 'Braver Search Recovery UI (iOS)' \
  -destination "id=$BRAVER_TEST_SIMULATOR" -parallel-testing-enabled NO
```

Inspect packaged Release apps with `scripts/check-release-access.py` to ensure
development fixtures are absent. Simulator and fixture tests do not replace an
App Store upgrade check with the host app closed.

### Prerequisites
- Apple Developer Program membership
- App Store Connect API key
- Xcode 15.1+ (recommended)
- GitHub Actions for CI/CD

### Certificates and Profiles Setup
1. **Distribution Certificates**
   - iOS/macOS Distribution Certificate
   - Mac Installer Distribution Certificate (for macOS pkg)
   - Store both certificates securely as base64 in GitHub Secrets:
     - `DISTRIBUTION_CERTIFICATE_BASE64`
     - `MAC_INSTALLER_CERTIFICATE_BASE64`
     - `CERTIFICATE_PASSWORD`

2. **Provisioning Profiles**
   - iOS App Store Profile (main app)
   - iOS App Store Profile (extension)
   - macOS App Store Profile (main app)
   - macOS App Store Profile (extension)
   - Store all profiles as base64 in GitHub Secrets:
     - `IOS_APP_PROFILE_BASE64`
     - `IOS_EXT_PROFILE_BASE64`
     - `MACOS_APP_PROFILE_BASE64`
     - `MACOS_EXT_PROFILE_BASE64`

3. **App Store Connect API**
   - Create API Key in App Store Connect
   - Store credentials in GitHub Secrets:
     - `APPLE_API_KEY_ID`
     - `APPLE_API_KEY_ISSUER_ID`
     - `APPLE_API_PRIVATE_KEY`
     - `APPLE_TEAM_ID`

### Xcode Project Setup
1. **Code Signing**
   - Set manual code signing for all targets
   - Match provisioning profile names with workflow:
     - iOS App: "Braver Search iOS App Store"
     - iOS Extension: "Braver Search iOS Extension App Store"
     - macOS App: "Braver Search macOS App Store"
     - macOS Extension: "Braver Search macOS Extension App Store"

2. **Build Settings**
   - Set `DEVELOPMENT_TEAM` to match your team ID
   - Enable App Groups capability if needed
   - Set proper bundle identifiers
   - Configure proper deployment targets

### App Icon Requirements
- Build with Xcode 16 or later for dark icon appearance support.
- iOS uses the 1024×1024 `icon-1024.png` (default) and `icon-dark-1024.png`
  (dark) in `Shared (App)/Assets.xcassets/AppIcon.appiconset`. Xcode generates
  the smaller sizes; macOS retains its explicit size variants.
- The dark icon follows the Home Screen icon appearance on iOS/iPadOS 18 or
  later, including Automatic when the system is in Dark Mode. Older systems
  use the default icon. No in-app icon switch is needed.
- Keep the default/App Store icon opaque and let the system apply rounded corners.
- `bash generate_icons.sh` regenerates the default, macOS, host, and extension
  icons from the checked-in default master using ImageMagick. To use a different
  master, set `SOURCE_ICON` to its absolute path. The separately authored dark
  icon is preserved.

Before release, install on an iPhone or iPad running iOS/iPadOS 18 or later and
check the Home Screen's Light, Dark, and Automatic icon appearances. For
Automatic, switch the system between Light and Dark Mode. Confirm the mascot
remains legible at both small and large icon sizes, and verify the default icon
on an older supported OS. See Apple's
[asset catalog icon configuration](https://developer.apple.com/documentation/xcode/configuring-your-app-icon).

### GitHub Actions Workflow
The repository includes a GitHub Actions workflow for automated deployment:
- Triggers on push to main or manual dispatch
- Builds both iOS and macOS targets
- Signs with provided certificates
- Creates proper installers
- Uploads to TestFlight and App Store
- Handles cleanup of sensitive data

To use the workflow:
1. Set up all required secrets in GitHub
2. Ensure Xcode project settings match workflow expectations
3. Test the workflow using manual dispatch
4. Monitor build and upload progress in Actions tab

### Troubleshooting
Common issues and solutions:
- **Code Signing Errors**: Verify certificate and profile matches
- **Build Errors**: Check Xcode version compatibility
- **Upload Errors**: Verify App Store Connect API credentials
- **Icon Validation**: Ensure no transparency in app icons
- **Extension Issues**: Verify manifest.json configuration

## License

This project is licensed under the MIT License with Commons Clause.

### Personal Use and Contributions (MIT License)
Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to:
- Use the software for personal, non-commercial purposes
- Modify the software for personal use
- Contribute improvements back to the main repository
- Fork the repository for personal projects

### Commons Clause Restriction
The Commons Clause restricts you from:
- Selling the software or modifications of it
- Using the software in commercial products without authorization
- Redistributing the software through commercial channels

### App Store Distribution
- Official distribution through the App Store is exclusively by Brenden Bishop
- Free download; the upcoming model offers an explicitly started 14-day trial and a choice of one-time lifetime prices
- Updates included
- App Store terms and EULA apply

### Privacy and Data Collection
- Search queries are sent to the selected search engine, not to our analytics service
- Settings and verified purchase evidence are stored locally
- Builds configured with PostHog send usage, setup diagnostic and purchase-outcome events using a random installation identifier
- No search query text, full browsing URLs, payment details or Apple Account credentials are included in analytics payloads
- [Privacy policy](https://www.bbish.dev/braver-search/privacy)

## Contributing

Keep internal analytics exports, business plans, release runbooks, and testing screenshots outside this public repository. The `docs/` directory is reserved for private local material and is ignored by Git.

We love contributions! Here's how:

### Ways to Contribute
- Submit bug reports
- Propose new features
- Improve documentation
- Submit pull requests
- Share the project
- Support via App Store purchase or donation

### Getting Started
1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to your branch
5. Open a Pull Request

For feature requests or inquiries:
- Email: btbishop93@gmail.com
- GitHub Issues: For bugs and improvements
 
