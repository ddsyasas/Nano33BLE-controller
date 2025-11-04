# Nano LED Controller - iOS BLE App

A simple iOS app to connect to your Arduino Nano 33 BLE Sense Lite and control an LED via Bluetooth Low Energy (BLE).

## Features

- 🔍 **Search for BLE Devices**: Scan and discover nearby Arduino Nano 33 BLE devices
- 🔗 **Easy Connection**: Simple one-tap connection to your "NanoLED" device
- 💡 **LED Control**: Turn the LED ON/OFF with large, easy-to-use buttons
- 📊 **Connection Status**: Visual feedback showing connection state
- ✨ **Modern UI**: Clean, intuitive SwiftUI interface

## Arduino Setup

Your Arduino code is already configured with:
- Service UUID: `180A`
- Characteristic UUID: `2A57`
- Device Name: `NanoLED`
- Commands: "ON" and "OFF" (UTF-8 strings)

## How to Build and Run

### Prerequisites
- macOS with Xcode 14.0 or later
- iOS device or simulator running iOS 15.0+
- Arduino Nano 33 BLE Sense Lite with the provided code uploaded

### Steps

1. **Open the Project**
   ```bash
   cd "NanoLEDController"
   open NanoLEDController.xcodeproj
   ```

2. **Configure Signing**
   - In Xcode, select the project in the navigator
   - Go to "Signing & Capabilities"
   - Select your Team or use "Automatically manage signing"

3. **Run on Device** (Physical iPhone/iPad recommended for BLE testing)
   - Connect your iOS device
   - Select it as the run destination
   - Click the Run button (▶️) or press Cmd+R

4. **Grant Bluetooth Permission**
   - When prompted, allow Bluetooth access

### Using the App

1. **Scan for Devices**
   - Tap "Search Available Devices"
   - Wait for scanning to complete (up to 10 seconds)

2. **Connect**
   - Your "NanoLED" device should appear in the list
   - Tap on it to connect

3. **Control the LED**
   - Tap the green "ON" button to turn the LED on
   - Tap the red "OFF" button to turn the LED off
   - The LED visualization will update to reflect the state

4. **Disconnect**
   - Tap "Disconnect" when finished
   - Or use "Done" to return to device scan

## Project Structure

```
NanoLEDController/
├── NanoLEDController/
│   ├── NanoLEDControllerApp.swift    # Main app entry point
│   ├── ContentView.swift              # Device scanning screen
│   ├── ControlView.swift              # LED control screen
│   ├── BluetoothManager.swift         # BLE connection manager
│   └── Info.plist                     # App configuration & permissions
└── NanoLEDController.xcodeproj/       # Xcode project file
```

## Troubleshooting

### Device Not Found
- Ensure your Arduino is powered on and running the BLE code
- Make sure the Arduino is advertising as "NanoLED"
- Try moving your iPhone closer to the Arduino
- Restart the Arduino and try scanning again

### Cannot Connect
- Check that Bluetooth is enabled on your iPhone
- Ensure no other device is connected to the Arduino
- Try restarting the app

### Commands Not Working
- Verify the connection status shows "Connected"
- Check that the characteristic UUID matches in both Arduino and iOS code
- Monitor the Arduino Serial output to see if commands are received

## Technical Details

- **Language**: Swift 5.0
- **Framework**: SwiftUI, CoreBluetooth
- **Minimum iOS**: 15.0
- **Architecture**: MVVM with ObservableObject pattern

## Notes

- BLE testing requires a physical iOS device (not available in simulator)
- The app filters devices to show only those with "Nano" or "LED" in their names
- Scanning automatically stops after 10 seconds to conserve battery
- Commands are sent as UTF-8 encoded strings

## License

Free to use for educational and personal projects.

