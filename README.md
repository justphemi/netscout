<div align="center">
  <img src="assets/icon/icon.png" width="120" height="120" style="border-radius: 24px" alt="Network Scout Icon"/>

  # Network Scout

  **Walk around your home. Find the best network spot. Instantly.**

  [![Download APK](https://img.shields.io/badge/⬇️%20Download%20APK-v1.0.0-00E676?style=for-the-badge&labelColor=0a0a0a)](https://github.com/justphemi/netscout/raw/main/build/app/outputs/flutter-apk/app-release.apk)

  ![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)
  ![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
  ![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
  ![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)

</div>

---

## What is Network Scout?

Most network apps tell you what your signal bars say which tbh is uselesss. How can ni have 4 full bars on 4G network but my messages still hangs? wtf? **Network Scout tells you the truth.**

Open the app, walk around your house or building, and it silently measures your actual network quality at every spot — every 500ms. No tapping. No saving. No thinking. Just walk, and the app remembers the best spot it found.

---

## Features

-  **Live score (0–100)** — composite of real ping latency + signal strength (dBm), updated every 500ms
-  **Real dBm reading** — not fake bars. Raw signal in decibels, the honest truth
-  **Best spot tracker** — automatically remembers the highest-scoring location as you walk
-  **Live graph** — 2-minute trail of your signal as you move through the building
-  **Carrier + network type** — shows MTN, Glo, Airtel, 9mobile, AT&T, Vodafone etc + 5G/4G/3G/2G
-  **Ambient background** — screen subtly shifts green (great) / amber (okay) / red (poor) based on current score
-  **Haptic buzz** — phone vibrates when a new best spot is found
-  **Ultra low data usage** — ping tests use ~1–2KB each. 30 minutes of scanning ≈ under 2MB total

---

## Why not just use Speedtest?

| Feature | Speedtest / Others | Network Scout |
|---|---|---|
| Data per test | 10–50MB | ~1–2KB |
| Updates | Manual, one at a time | Automatic, every 500ms |
| Walk-around use |  Not designed for it |  Built exactly for this |
| Honest signal |  Shows carrier bars |  Real dBm + ping |
| Best spot memory |  |  Auto-tracked |

---

## Download

<div align="center">

[![Download APK](https://img.shields.io/badge/⬇️%20Download%20for%20Android-app--release.apk-00E676?style=for-the-badge&labelColor=111111&logo=android)](https://github.com/justphemi/netscout/raw/main/build/app/outputs/flutter-apk/app-release.apk)

> **Android only** · Minimum Android 5.0 (API 21) · No Play Store required  
> Enable **"Install from unknown sources"** in your Android settings before installing.

</div>

---

## How it works

```
Open app → permissions granted → scanning begins automatically

Every 500ms:  reads signal strength (dBm) + network type + carrier
Every 2s:     fires a tiny ping (~1KB) to measure real internet latency

Score = signal component (0–60pts) + ping component (0–40pts)

As you walk:
  → Current score updates live on the gauge
  → Graph trails your last 2 minutes of movement
  → "Best spot" banner updates if current score beats the record
  → Phone buzzes when new best is found
  → Background color shifts with signal quality
```

---

## Score breakdown

| Score | Label | Signal | Ping |
|---|---|---|---|
| 75–100 |  Great | -60 dBm or better | Under 80ms |
| 45–74 |  Okay | -70 to -80 dBm | 80–300ms |
| 0–44 |  Poor | -90 dBm or worse | 300ms+ or no internet |

---

## Why bars lie

Your phone shows 4 bars but nothing loads? Here's why:

- **Bars** = how loud the tower signal is. You can hear it clearly but it's still not serving you data.
- **Congestion** = the tower is overloaded with users. Full bars, zero bandwidth.
- **Backhaul** = the tower's own internet connection might be weak.

Network Scout bypasses all of this by measuring **real latency** — can your phone actually reach the internet right now, and how fast?

---

## Permissions required

| Permission | Why |
|---|---|
| `ACCESS_FINE_LOCATION` | Required by Android to read cell signal strength and tower info |
| `READ_PHONE_STATE` | To read carrier name and network type from SIM |
| `INTERNET` | For ping tests (uses ~1–2KB per ping) |
| `ACCESS_WIFI_STATE` | To read WiFi signal strength when on WiFi |

---

## Works anywhere

-  Nigeria — MTN, Glo, Airtel, 9mobile
-  USA — AT&T, Verizon, T-Mobile
-  UK — EE, O2, Vodafone, Three
-  Anywhere — carrier name comes from your SIM, works globally

---

## Build from source

```bash
# Clone the repo
git clone https://github.com/justphemi/netscout.git
cd network-scout

# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Build release APK
flutter build apk --release
```

**Requirements:** Flutter 3.0+, Dart 3.0+, Android SDK

---

## Tech stack

| Package | Purpose |
|---|---|
| `flutter_internet_signal` | Real dBm signal strength (mobile + WiFi) |
| `carrier_info` | Carrier name + network type from SIM |
| `connectivity_plus` | Connection type detection |
| `permission_handler` | Runtime permissions |
| `http` | Lightweight ping tests |
| `fl_chart` | Live signal graph |

---

## License

MIT © 2025 — free to use, modify, and distribute.

---

<div align="center">
  <sub>Built with Flutter </sub>
</div>