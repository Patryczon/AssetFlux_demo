import 'package:flutter/material.dart';
import 'package:assetflux_flutter/assetflux_flutter.dart';

// ── Replace with your credentials from the AssetFlux dashboard ──────────────
// Settings > API Keys  →  Project ID (af_...) and SDK Key (afk_...)
const _projectId = 'af_00000000000000000000000000000000';
const _apiKey =
    'afk_0000000000000000000000000000000000000000000000000000000000000000';
// ─────────────────────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await AssetFlux.init(
      projectId: _projectId,
      apiKey: _apiKey,
      config: const AssetFluxConfig(
        cacheTTL: Duration(hours: 24),
        refreshInterval: Duration(minutes: 15),
        debug: true,
      ),
    );
  } catch (e) {
    debugPrint('AssetFlux init failed: $e');
  }

  runApp(const AssetFluxDemoApp());
}

class AssetFluxDemoApp extends StatelessWidget {
  const AssetFluxDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AssetFlux Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ─── Home page ───────────────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Asset keys that match the ones you created in the dashboard.
  final _assets = const [
    'home.hero.banner',
    'home.promo.card',
    'home.logo',
  ];

  @override
  void initState() {
    super.initState();
    _prefetch();
  }

  Future<void> _prefetch() async {
    if (!AssetFlux.isInitialized) return;
    try {
      await AssetFlux.prefetchPattern('home.*');
      debugPrint('Prefetched home.* assets');
    } catch (e) {
      debugPrint('Prefetch failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('AssetFlux Demo')),
      body: RefreshIndicator(
        onRefresh: () async {
          await AssetFlux.refreshManifest();
          setState(() {}); // rebuild to show new images
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── SDK status card ──────────────────────────────────────────
            _StatusCard(),
            const SizedBox(height: 24),

            // ── Remote images ────────────────────────────────────────────
            Text('Remote Images', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'These images are managed remotely. Change them in the dashboard '
              'and pull-to-refresh to see updates.',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            for (final key in _assets) ...[
              _AssetCard(assetKey: key),
              const SizedBox(height: 12),
            ],

            // ── Actions ──────────────────────────────────────────────────
            const SizedBox(height: 12),
            Text('Actions', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _ActionButton(
              icon: Icons.refresh,
              label: 'Refresh manifest',
              onPressed: () async {
                await AssetFlux.refreshManifest();
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Manifest refreshed')),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            _ActionButton(
              icon: Icons.delete_outline,
              label: 'Clear cache',
              onPressed: () async {
                await AssetFlux.clearCache();
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cache cleared')),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            _ActionButton(
              icon: Icons.download,
              label: 'Prefetch all',
              onPressed: () async {
                await AssetFlux.prefetchAll(_assets);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Assets prefetched')),
                  );
                }
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── SDK status card ─────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (!AssetFlux.isInitialized) {
      return Card(
        color: cs.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: cs.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'SDK not initialized — check your Project ID and API Key.',
                  style: TextStyle(color: cs.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  'SDK Initialized',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _row('Project', AssetFlux.projectId),
            _row('Environment', AssetFlux.environment.name),
            _row('Identifier', AssetFlux.identifier ?? '(device)'),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Asset card with RemoteImage ─────────────────────────────────────────────

class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.assetKey});
  final String assetKey;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          SizedBox(
            height: 200,
            width: double.infinity,
            child: RemoteImage(
              assetKey,
              fit: BoxFit.cover,
              placeholder: const ShimmerPlaceholder(),
              errorWidget: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_not_supported_outlined, size: 40, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Asset not found', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              fallbackAsset: 'assets/images/placeholder.png',
            ),
          ),

          // Info row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assetKey,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace'),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap "Debug" to inspect version & rollout info',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Debug info',
                  icon: const Icon(Icons.bug_report_outlined, size: 20),
                  onPressed: () => _showDebug(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDebug(BuildContext context) {
    if (!AssetFlux.isInitialized) return;

    final info = AssetFlux.getDebugInfo(assetKey);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(assetKey),
        content: SingleChildScrollView(
          child: Text(
            info.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

// ─── Action button ───────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: AssetFlux.isInitialized ? onPressed : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
