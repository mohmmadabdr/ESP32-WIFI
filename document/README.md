# Air Monitor app

Layers: `Presentation` (GetView pages) → `Controllers` (GetX state, one Provider per feature)
→ `Core/Helper/ApiHelper` → the ESP32 on the home network. Models live in `Features/<F>/Data/Models`.
`Core` never imports Controllers or Presentation.

How a device is found:
1. The QR on the device holds `AIRMON:<id>` (last 3 bytes of the ESP32 MAC).
2. The app broadcasts `AIRMON_DISCOVER` on UDP port 4210; each device answers `AIRMON|<id>|<ip>`.
3. The app saves `{id, name, ip}` and polls `http://<ip>/data` every 2 s.
4. If the device stops answering, the app broadcasts again to find its new IP.

Rule: one dated doc per change, `document/YYYY-MM-DD_<topic>.md`.
