# AssetFlux Demo

Example apps showing how to integrate [AssetFlux](https://assetflux.io) into your mobile projects. Update your app's images remotely — no app store release required.

## What's inside

| Directory | Platform | Description |
|-----------|----------|-------------|
| [`flutter/`](./flutter) | Flutter | Complete Flutter app with RemoteImage, prefetching, and cache management |
| [`react-native/`](./react-native) | React Native | Complete React Native app with RemoteImage, prefetching, and cache management |

## Quick start

### 1. Get your credentials

Sign up at [assetflux.io](https://app.assetflux.io/register) and grab your **Project ID** and **API Key** from **Settings > API Keys**.

```
Project ID:  af_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
API Key:     afk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

### 2. Upload an image

Go to the [dashboard](https://app.assetflux.io), create an asset key (e.g. `home.hero.banner`), and upload an image.

### 3. Run a demo app

```bash
# Flutter
cd flutter
flutter pub get
flutter run

# React Native
cd react-native
npm install
npx react-native run-ios   # or run-android
```

### 4. Change the image remotely

Go back to the dashboard, upload a new version of the same asset, publish it — and watch the app update without rebuilding.

## How it works

```
Dashboard                          Mobile App
┌──────────────┐                  ┌──────────────────┐
│ Upload v2.0  │───── CDN ──────▶│  RemoteImage()   │
│ of banner    │                  │  auto-updates    │
│              │                  │  with new version│
│ Publish      │──── Manifest ──▶│  SDK checks for  │
│              │                  │  changes on      │
│              │                  │  configurable    │
│              │                  │  interval        │
└──────────────┘                  └──────────────────┘
```

The SDK periodically checks for manifest updates. When you publish a new image version in the dashboard, the SDK detects the change and swaps the image — no code changes, no release.

## Key features demonstrated

- **RemoteImage widget/component** — drop-in replacement for local images
- **Prefetching** — preload critical assets on app start
- **Cache management** — offline-first with configurable TTL
- **Gradual rollouts** — percentage-based rollout via device/user identifiers
- **Debug info** — inspect asset versions, rollout buckets, and cache state

## Documentation

- [Flutter SDK docs](https://docs.assetflux.io/#/flutter/README)
- [React Native SDK docs](https://docs.assetflux.io/#/react-native/README)
- [Concepts & architecture](https://docs.assetflux.io/#/CONCEPTS)

## License

MIT
