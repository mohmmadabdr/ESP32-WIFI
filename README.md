# ESP32-WIFI

Flutter app for the ESP32-S3 air monitor (DHT22 + MQ135). It works on the home WiFi:
scan the QR code on the device, and the app finds it on the network and shows
temperature, humidity and air quality live.

- How it works: [document/README.md](document/README.md)
- First-time setup (Android/iOS folders and permissions): [SETUP.md](SETUP.md)

```
flutter create --project-name air_monitor --org com.airmonitor --platforms android,ios .
flutter pub get
flutter run
```
