import React, {useCallback, useEffect, useState} from 'react';
import {
  Alert,
  RefreshControl,
  SafeAreaView,
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from 'react-native';
import {
  AssetFlux,
  RemoteImage,
  ShimmerPlaceholder,
  FallbackMode,
} from '@assetflux.io/react-native';
import {
  ASSETFLUX_PROJECT_ID,
  ASSETFLUX_API_KEY,
  ASSET_KEYS,
} from './src/config';

// ─── Initialization ──────────────────────────────────────────────────────────

async function initSDK() {
  try {
    await AssetFlux.init({
      projectId: ASSETFLUX_PROJECT_ID,
      apiKey: ASSETFLUX_API_KEY,
      config: {
        cacheTTL: 24 * 60 * 60 * 1000, // 24 h
        refreshInterval: 15 * 60 * 1000, // 15 min
        fallbackBehavior: FallbackMode.CacheFirst,
        debug: true,
      },
    });
    console.log('AssetFlux initialized');
  } catch (e) {
    console.warn('AssetFlux init failed:', e);
  }
}

// ─── App ─────────────────────────────────────────────────────────────────────

export default function App() {
  const [ready, setReady] = useState(false);
  const [refreshing, setRefreshing] = useState(false);
  const [, setTick] = useState(0); // force re-render after manifest refresh

  useEffect(() => {
    initSDK().then(() => setReady(true));
  }, []);

  // Listen for manifest updates from the SDK
  useEffect(() => {
    const unsub = AssetFlux.addManifestListener(() => {
      setTick(t => t + 1);
    });
    return unsub;
  }, []);

  const onRefresh = useCallback(async () => {
    setRefreshing(true);
    try {
      await AssetFlux.refreshManifest();
    } finally {
      setRefreshing(false);
      setTick(t => t + 1);
    }
  }, []);

  if (!ready) {
    return (
      <SafeAreaView style={styles.center}>
        <Text style={styles.loadingText}>Initializing AssetFlux...</Text>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="dark-content" />

      <ScrollView
        contentContainerStyle={styles.scroll}
        refreshControl={
          <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
        }>
        {/* Header */}
        <Text style={styles.title}>AssetFlux Demo</Text>
        <Text style={styles.subtitle}>
          Pull to refresh after changing images in the dashboard.
        </Text>

        {/* Remote images */}
        <Text style={styles.sectionTitle}>Remote Images</Text>
        {ASSET_KEYS.map(key => (
          <AssetCard key={key} assetKey={key} />
        ))}

        {/* Actions */}
        <Text style={styles.sectionTitle}>Actions</Text>
        <ActionButton
          label="Refresh manifest"
          onPress={async () => {
            await AssetFlux.refreshManifest();
            setTick(t => t + 1);
            Alert.alert('Done', 'Manifest refreshed');
          }}
        />
        <ActionButton
          label="Clear cache"
          onPress={async () => {
            await AssetFlux.clearCache();
            setTick(t => t + 1);
            Alert.alert('Done', 'Cache cleared');
          }}
        />
        <ActionButton
          label="Prefetch all"
          onPress={async () => {
            await AssetFlux.prefetchAll([...ASSET_KEYS]);
            Alert.alert('Done', 'Assets prefetched');
          }}
        />
      </ScrollView>
    </SafeAreaView>
  );
}

// ─── Asset card ──────────────────────────────────────────────────────────────

function AssetCard({assetKey}: {assetKey: string}) {
  const showDebug = async () => {
    try {
      const info = await AssetFlux.getDebugInfo(assetKey);
      const text = Object.entries(info)
        .map(([k, v]) => `${k}: ${v}`)
        .join('\n');
      Alert.alert(assetKey, text);
    } catch {
      Alert.alert('Error', 'Could not fetch debug info');
    }
  };

  return (
    <View style={styles.card}>
      <RemoteImage
        assetKey={assetKey}
        style={styles.image}
        resizeMode="cover"
        placeholder={<ShimmerPlaceholder width={999} height={200} />}
        errorWidget={
          <View style={styles.errorBox}>
            <Text style={styles.errorText}>Asset not found</Text>
          </View>
        }
        fadeInDuration={300}
      />
      <View style={styles.cardFooter}>
        <View style={styles.cardInfo}>
          <Text style={styles.assetKey}>{assetKey}</Text>
          <Text style={styles.hint}>Tap debug to inspect version info</Text>
        </View>
        <TouchableOpacity onPress={showDebug} style={styles.debugBtn}>
          <Text style={styles.debugBtnText}>Debug</Text>
        </TouchableOpacity>
      </View>
    </View>
  );
}

// ─── Action button ───────────────────────────────────────────────────────────

function ActionButton({
  label,
  onPress,
}: {
  label: string;
  onPress: () => Promise<void>;
}) {
  const [loading, setLoading] = useState(false);

  const handle = async () => {
    setLoading(true);
    try {
      await onPress();
    } finally {
      setLoading(false);
    }
  };

  return (
    <TouchableOpacity
      style={[styles.actionBtn, loading && styles.actionBtnDisabled]}
      onPress={handle}
      disabled={loading}
      activeOpacity={0.7}>
      <Text style={styles.actionBtnText}>
        {loading ? `${label}...` : label}
      </Text>
    </TouchableOpacity>
  );
}

// ─── Styles ──────────────────────────────────────────────────────────────────

const styles = StyleSheet.create({
  container: {flex: 1, backgroundColor: '#fafafa'},
  center: {flex: 1, justifyContent: 'center', alignItems: 'center'},
  scroll: {padding: 16, paddingBottom: 40},

  title: {fontSize: 28, fontWeight: '700', marginBottom: 4},
  subtitle: {fontSize: 14, color: '#666', marginBottom: 24},

  sectionTitle: {
    fontSize: 18,
    fontWeight: '600',
    marginTop: 24,
    marginBottom: 12,
  },

  loadingText: {fontSize: 16, color: '#999'},

  // Asset card
  card: {
    backgroundColor: '#fff',
    borderRadius: 12,
    marginBottom: 12,
    overflow: 'hidden',
    shadowColor: '#000',
    shadowOpacity: 0.06,
    shadowOffset: {width: 0, height: 2},
    shadowRadius: 8,
    elevation: 2,
  },
  image: {width: '100%', height: 200},
  cardFooter: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 12,
  },
  cardInfo: {flex: 1},
  assetKey: {fontFamily: 'monospace', fontWeight: '600', fontSize: 13},
  hint: {fontSize: 11, color: '#999', marginTop: 2},
  debugBtn: {
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 6,
    backgroundColor: '#f0e6ff',
  },
  debugBtnText: {fontSize: 12, fontWeight: '600', color: '#7C3AED'},

  // Error state
  errorBox: {
    height: 200,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#f5f5f5',
  },
  errorText: {color: '#999'},

  // Action buttons
  actionBtn: {
    backgroundColor: '#f0e6ff',
    paddingVertical: 14,
    borderRadius: 10,
    alignItems: 'center',
    marginBottom: 8,
  },
  actionBtnDisabled: {opacity: 0.5},
  actionBtnText: {fontWeight: '600', color: '#7C3AED'},
});
