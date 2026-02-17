# AssetFlux Flutter Demo

A complete Flutter app demonstrating the [AssetFlux Flutter SDK](https://pub.dev/packages/assetflux_flutter).

## Prerequisites

- Flutter 3.0+
- An [AssetFlux account](https://app.assetflux.io/register) (free tier available)

## Setup

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Add your credentials

Open `lib/main.dart` and replace the placeholder values:

```dart
const _projectId = 'af_your_project_id_here';
const _apiKey    = 'afk_your_api_key_here';
```

You can find these in the [AssetFlux dashboard](https://app.assetflux.io) under **Settings > API Keys**.

### 3. Create assets in the dashboard

Create the following asset keys in your project:

| Asset Key | Description |
|-----------|-------------|
| `home.hero.banner` | Main hero banner image |
| `home.promo.card` | Promotional card image |
| `home.logo` | App logo |

Upload an image to each asset and **publish** it.

### 4. Run the app

```bash
flutter run
```

## What the demo shows

### RemoteImage widget

```dart
RemoteImage(
  'home.hero.banner',
  fit: BoxFit.cover,
  placeholder: const ShimmerPlaceholder(),
  errorWidget: const Icon(Icons.error),
  fallbackAsset: 'assets/images/placeholder.png',
)
```

Drop-in replacement for `Image.asset()`. The SDK resolves the correct image version and density variant automatically.

### Prefetching

```dart
await AssetFlux.prefetchPattern('home.*');
```

Preloads assets matching a pattern so they display instantly when the user navigates to them.

### Pull-to-refresh

Pull down on the list to trigger `AssetFlux.refreshManifest()`. If you uploaded a new version in the dashboard, the images update immediately.

### Debug info

Tap the bug icon on any asset card to see:
- Current version number
- Rollout bucket assignment
- Cache state
- Target density variant

### Cache management

- **Refresh manifest** — check for new versions
- **Clear cache** — force re-download all assets
- **Prefetch all** — download all listed assets ahead of time

## Try the versioning flow

1. Run the app — you'll see your uploaded images
2. Go to the dashboard and upload a **new version** of `home.hero.banner`
3. Publish the new version
4. Pull-to-refresh in the app
5. The banner updates instantly — no rebuild, no release

## SDK reference

- [Flutter SDK docs](https://docs.assetflux.io/#/flutter/README)
- [pub.dev package](https://pub.dev/packages/assetflux_flutter)
- [GitHub](https://github.com/Patryczon/AssetFlux_flutter)
