import 'package:flutter/material.dart';
import '../../services/ab_testing_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ab = ABTestingService.instance;

  @override
  void initState() {
    super.initState();
    _ab.logScreenView('home_screen');

    // Catat banner impression jika banner tampil (Variant B)
    if (_ab.showBanner) {
      _ab.logBannerShown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final btnColor = _ab.resolveColor(_ab.buttonColor);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase A/B Testing Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            // ── INFO CARD ─────────────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Remote Config Values (Active)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    _ConfigRow('button_color',  _ab.buttonColor),
                    _ConfigRow('cta_text',      _ab.ctaText),
                    _ConfigRow('show_banner',   '${_ab.showBanner}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── PROMO BANNER (hanya muncul di Variant B) ──────────────────
            if (_ab.showBanner) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade400),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.local_offer, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Promo spesial! Diskon 30% hari ini saja 🎉',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            const Spacer(),

            // ── CTA BUTTON (warna & teks dikontrol A/B) ───────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: btnColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  // ⚡ Ini adalah conversion event utama A/B test
                  await _ab.logCtaButtonPressed();
                  await _ab.logPurchase(value: 99000, currency: 'IDR');

                  if (!mounted) return;
                  Navigator.of(context).pushNamed('/wellcome');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Event "cta_button_pressed" terkirim ke Analytics!'),
                      backgroundColor: btnColor,
                    ),
                  );
                },
                child: Text(
                  _ab.ctaText,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Widget helper untuk menampilkan key-value Remote Config
class _ConfigRow extends StatelessWidget {
  const _ConfigRow(this._key, this.value);
  final String _key;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(_key,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
          ),
          Chip(
            label: Text(value,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            backgroundColor: Colors.deepPurple.shade50,
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}