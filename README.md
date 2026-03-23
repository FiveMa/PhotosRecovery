# Photos Recovery App

Photos Recovery is a modern macOS application built with SwiftUI that helps you extract your original photos and videos from a macOS Photos Library (`.photoslibrary` package). This is especially useful if your Photos app can no longer open the library due to corruption or if you just want to bulk-extract all the raw image files to a standard folder hierarchy.

## Requirements
- macOS 11.0 or newer.

## Installation & Usage

### 1. Installation
1. **Download the App**: Download the latest `.dmg` from the project's [Releases](https://github.com/yourusername/PhotosRecovery/releases) page.
2. **Install**: Open the `.dmg`, then drag and drop `PhotosRecovery.app` into your `/Applications` folder.
3. **Open**: Launch the app. If you see a security warning, go to settings -> Privacy & Security (Bottom) -> **Open anyway**.

### 2. How to use the App
1. **Select Source Library**: Click on "Select Library" and navigate to your `Pictures` folder (or wherever your `.photoslibrary` file is located). Select it.
2. **Select Destination Folder**: Click on "Select Folder" and pick an empty folder where you want all extracted photos to be saved (e.g., a new folder on your Desktop).
3. **Start Extraction**: Click the "Start Extraction" button.
4. Wait for the progress bar to complete. All your original photos and videos will now be safely copied to your destination folder!

### 3. Build from Xcode
1. Open `PhotosRecovery.xcodeproj` in Xcode 14 or later.
2. Select your Mac as the destination target.
3. Press `Cmd + R` (or click the Play button) to build and run the app.