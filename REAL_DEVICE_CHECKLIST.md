# DoomWrangler Real-Device Validation Checklist

## Required Xcode Capabilities

Enable these in both targets before on-device testing:

- DoomWrangler (app target)
  - App Groups: `group.com.doomteem.DoomWrangler`
  - Family Controls (Screen Time)
- DoomWranglerMonitor (extension target)
  - App Groups: `group.com.doomteem.DoomWrangler`
  - Family Controls / Device Activity monitoring support

## Functional Verification Flow

1. Install on a physical iPhone signed with a provisioning profile that includes Screen Time capabilities.
2. Launch the app and tap **Wrangle Your Scroll, Partner!**.
3. Approve FamilyControls authorization when prompted.
4. Open **Settings** tab and pick apps in **Select Apps to Monitor**.
5. Set a small daily goal value for fast test loops.
6. Use one selected app until threshold is reached.
7. Confirm extension behavior:
   - shield/restriction applies to selected app(s),
   - local notification is delivered,
   - app receives shared defaults flag update.
8. Return to DoomWrangler and verify:
   - cowboy animation appears,
   - reward loop updates ranch points.
9. Dismiss animation and verify no stale flags remain in shared defaults.

## Known Local Environment Limitation

`xcodebuild` cannot run in this environment because full Xcode is not the active developer directory. Build and run validation should be executed from Xcode.app on your machine.
