# Twinwave 1.3.2

Twinwave is a small native audio panel for Macs running macOS 14.2 or later. The local build script targets Apple silicon; the App Store Xcode scheme builds for Apple silicon and Intel. The top row follows the default input. While the selected mic is idle, twelve stationary dots mark the baseline. When another process uses that mic, an inset mint or dark teal highlight appears behind the input controls, even during silence. After the last other client releases the mic, Twinwave closes its input stream and clears its peak history. The bottom row follows the default output. Each meter shows the last twelve peak measurements, with the newest on the right.

## Screenshots

Light and dark appearances, plus the output picker and placement menu. These views are rendered from Twinwave’s native UI; the highlighted microphone uses a sample active-input state.

| Light appearance | Dark appearance |
| --- | --- |
| ![Twinwave light panel with microphone activity highlight](docs/images/panel-light.png) | ![Twinwave dark panel with microphone activity highlight](docs/images/panel-dark.png) |

| Choose an output | Place the panel |
| --- | --- |
| ![Twinwave output menu showing available audio devices](docs/images/output-picker.png) | ![Twinwave menu with corner placement and audio retry controls](docs/images/placement-menu.png) |

## Build and run

With Apple's Command Line Tools or Xcode and the macOS 14.2 SDK or newer installed, run `./build.sh` in this directory. The optimized, ad-hoc signed app is written to `build/Twinwave.app`. Set `SIGN_IDENTITY` to use a local signing certificate instead. Copy the app to Applications and open it.

## Controls

On first launch, click **Show Audio Panel** in the welcome window. The panel opens above ordinary windows with both device names visible. Open Twinwave again in Finder to bring the panel back to the front.

Click the chevron to see full device names. Click a name to choose a system default from its menu. Drag an icon, type label, meter, or empty part of the panel to float it anywhere on the display, including beside the Dock. Right-click for Bottom Left, Bottom Right, Retry Audio Access, or Quit Twinwave. A corner choice collapses the panel and puts it behind ordinary windows. Twinwave remembers your placement and display. Launching again brings the panel forward.

When another app fills the panel’s display, Twinwave leaves just an inward-pointing arrow at the nearest side of the screen. The arrow keeps the panel’s current height and vertical position. Click it to show the full panel. Right-click and choose **Hide at Edge** to tuck it away again. Leaving full screen restores the previous position and device-name visibility, even after a temporary reveal. A full-screen window on another display does not trigger this behavior.

## Audio access

Allow microphone and system audio recording when macOS prompts. If access was previously denied, enable Twinwave in System Settings → Privacy & Security under Microphone or Screen & System Audio Recording, then use Retry Audio Access. Relaunch if macOS requests it. A disconnected microphone displays “No input.” A running capture that stops delivering buffers displays “No audio data.”

Every quarter second, Twinwave checks other Core Audio processes for active input on the selected mic. This check only reads properties. When another client is active and permission is granted, input uses an input-only HAL audio unit bound to the default microphone. Output uses private, unmuted Core Audio process taps scoped to the selected output's streams. A private aggregate device reads the taps. Both paths reduce each incoming buffer to a peak, and the UI retains twelve levels per row. The app does not write audio files or use the network.


## Mac App Store build

The shared **Twinwave App Store** Xcode scheme uses App Sandbox and builds a universal app. Copy `Configuration/Local.xcconfig.example` to `Configuration/Local.xcconfig` and enter your own enrolled developer team. Do not commit signing configuration, certificates, or provisioning profiles.

Version 1.3.2 (17) adds the first-launch window, foreground reopening and automatic full-screen behavior. App Store availability depends on approval. See [release preparation](docs/APP_STORE.md).

## Tests and privacy

Run `bash scripts/test.sh` for audio-buffer, screen geometry and presentation-state checks. Run Xcode’s Analyze action on the App Store scheme for static analysis. Live metering, permission, routing, and device compatibility still require hardware checks.

Twinwave stores panel placement and welcome preferences locally. It does not save recordings, upload audio, collect analytics, or require an account. See [privacy](docs/PRIVACY.md) and [security review](docs/SECURITY_REVIEW.md).

[Support and bug reports](https://github.com/XiupengMa/Twinwave/issues) · [MIT license](LICENSE)
