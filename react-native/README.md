# AssetFlux React Native Demo

A complete React Native app demonstrating the [@assetflux.io/react-native](https://www.npmjs.com/package/@assetflux.io/react-native) SDK.

## Prerequisites

- Node.js 18+
- React Native CLI environment set up ([guide](https://reactnative.dev/docs/set-up-your-environment))
- An [AssetFlux account](https://app.assetflux.io/register) (free tier available)

## Setup

### 1. Install dependencies

```bash
npm install

# iOS only
cd ios && pod install && cd ..
```

### 2. Add your credentials

Open `src/config.ts` and replace the placeholder values:

```ts
export const ASSETFLUX_PROJECT_ID = 'af_your_project_id_here';
export const ASSETFLUX_API_KEY    = 'afk_your_api_key_here';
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
# iOS
npx react-native run-ios

# Android
npx react-native run-android
```

## What the demo shows

### RemoteImage component

```tsx
<RemoteImage
  assetKey="home.hero.banner"
  style={{ width: '100%', height: 200 }}
  resizeMode="cover"
  placeholder={<ShimmerPlaceholder width={999} height={200} />}
  errorWidget={<Text>Asset not found</Text>}
  fadeInDuration={300}
/>
```

Drop-in replacement for `<Image />`. The SDK resolves the correct image version and density variant automatically.

### Pull-to-refresh

Pull down on the list to trigger `AssetFlux.refreshManifest()`. If you uploaded a new version in the dashboard, the images update immediately.

### Manifest listener

```ts
const unsub = AssetFlux.addManifestListener(() => {
  // re-render when new versions are available
});
```

The SDK calls your listener when the manifest refreshes in the background, so the UI can react to new image versions.

### Debug info

Tap "Debug" on any asset card to see:
- Current version number
- Rollout bucket assignment
- Cache state
- Available density variants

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

- [React Native SDK docs](https://docs.assetflux.io/#/react-native/README)
- [npm package](https://www.npmjs.com/package/@assetflux.io/react-native)
