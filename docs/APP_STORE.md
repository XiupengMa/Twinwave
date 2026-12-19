# Twinwave App Store release

Version 1.3.2 (17) addresses the startup visibility and subtitle feedback on build 16. Release is configured to occur automatically after approval.

- Title: Twinwave
- Subtitle: Audio Levels at a Glance
- Category: Utilities
- Bundle ID: com.cheeseapps.twinwave (registered)
- Version/build: 1.3.2 (17)
- Minimum macOS: 14.2
- Architectures: Apple silicon and Intel (runtime testing on Apple silicon only)
- Sandbox: audio input; no network or file access entitlement
- Data collection: none in the inspected source
- Price/regions: US$0.99 base price, worldwide availability

## Build

Copy Configuration/Local.xcconfig.example to Configuration/Local.xcconfig and set the enrolled developer team. Archive the shared Twinwave App Store scheme with Xcode. Keep certificates, provisioning profiles and team-local configuration out of source control. The original build.sh remains the local nonsandboxed build.

## Listing draft

See your Mac’s input and output levels in a small, native audio panel. Expand Twinwave to check device names, then choose a microphone or output directly from its menus.

- Follow your selected input and output with compact peak meters.
- See when another app is using the selected microphone.
- Switch system audio devices without opening Sound settings.
- Keep the panel in a bottom corner or drag it where you need it.
- Move the panel out of the way automatically during full-screen playback.
- Work entirely on your Mac. No accounts, uploads, ads, or subscriptions.

Microphone and system-audio permission are required for metering. The microphone meter measures while another audio client is using the selected input. Twinwave shows levels; it does not save recordings or enhance audio.

## Launch and full-screen checks

1. On a clean install, confirm the centered welcome window appears before any audio request. Close it and relaunch to check the welcome window reappears. Click **Show Audio Panel** and verify both rows are visible above other windows.
2. Pin the panel behind a normal window and open Twinwave in Finder. Check that one expanded panel appears above other windows.
3. Drag the panel to the left half of the screen. Enter full screen in another app. Check for only a narrow arrow on the left edge at the original height. Click it and toggle the device names. Exit full screen and check that the original placement and name visibility return.
4. Repeat on the right with names hidden. Check that normal maximized windows and full-screen windows on a different display do not interfere.

## Release verification

- Build and archive with App Sandbox and distribution signing.
- Verify system-output metering, microphone activity and peaks, and device switching in the sandboxed build; restore original devices afterward.
- Verify permission denial/retry, quit/relaunch, panel dragging, menus, and placement persistence.
- Public support/privacy URLs, two store screenshots, age rating, Data Not Collected privacy label, pricing, and review contact are configured. Remaining hardware and runtime verification limits are documented in [SECURITY_REVIEW.md](SECURITY_REVIEW.md).
