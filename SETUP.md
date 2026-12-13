# Setup

## 1. Create the platform folders
Inside this folder run:

```
flutter create --project-name air_monitor --org com.airmonitor --platforms android,ios .
flutter pub get
```

`flutter create .` keeps the existing `lib/`, `pubspec.yaml` and `test/`, and only adds `android/` and `ios/`.
If it replaced `test/widget_test.dart`, delete that file (it tests the default counter app).

## 2. Android: android/app/src/main/AndroidManifest.xml
Add these lines above `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

And add this attribute inside the `<application ...>` tag (the device speaks plain http):

```xml
android:usesCleartextTraffic="true"
```

## 3. iOS: ios/Runner/Info.plist (only if you build for iPhone)

```xml
<key>NSCameraUsageDescription</key>
<string>Scan the QR code on your device</string>
<key>NSLocalNetworkUsageDescription</key>
<string>Find your Air Monitor on the home WiFi</string>
<key>NSAppTransportSecurity</key>
<dict><key>NSAllowsLocalNetworking</key><true/></dict>
```

Note: on iPhone, sending UDP broadcasts needs Apple's multicast networking entitlement
(com.apple.developer.networking.multicast), which you request from Apple. Start with Android.

## 4. Run
```
flutter test
flutter run
```
