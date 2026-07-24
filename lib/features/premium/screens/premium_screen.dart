import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/services/purchase_service.dart';
import '../../../core/services/storage_service.dart';

class PremiumScreen extends StatefulWidget {
  final StorageService storage;

  const PremiumScreen({super.key, required this.storage});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen>
    with SingleTickerProviderStateMixin {
  bool _isYearly = true;
  bool _isLoading = false;
  late final AnimationController _shimmer;
  late final PurchaseService _purchaseService;
  StreamSubscription<PurchaseResult>? _resultSub;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _purchaseService = PurchaseService(widget.storage);
    _purchaseService.initialize().then((_) {
      if (mounted) setState(() {});
    });

    _resultSub = _purchaseService.purchaseResults.listen(_onResult);
  }

  @override
  void dispose() {
    _shimmer.dispose();
    _resultSub?.cancel();
    _purchaseService.dispose();
    super.dispose();
  }

  // ─── Purchase Flow ────────────────────────────────────────────────────────

  Future<void> _startPurchase() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final productId =
        _isYearly ? PurchaseService.kYearlyId : PurchaseService.kMonthlyId;

    try {
      await _purchaseService.buy(productId);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnack('Bir hata oluştu. Lütfen tekrar dene.');
      }
    }
  }

  void _onResult(PurchaseResult result) {
    if (!mounted) return;
    switch (result) {
      case PurchaseSuccess():
        setState(() => _isLoading = false);
        Navigator.of(context).pop();
        _showSuccessSnack(context);
      case PurchaseError(:final message):
        setState(() => _isLoading = false);
        _showErrorSnack(message);
      case PurchasePending():
        setState(() => _isLoading = true);
      case PurchaseCancelled():
        setState(() => _isLoading = false);
    }
  }

  Future<void> _restorePurchases() async {
    setState(() => _isLoading = true);
    await _purchaseService.restorePurchases();
    if (mounted) setState(() => _isLoading = false);
  }

  void _showErrorSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showSuccessSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1E1E2E),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Row(
          children: [
            Text('🎉', style: TextStyle(fontSize: 18)),
            SizedBox(width: 10),
            Text(
              'CodeBite Pro aktif! Tüm bölümlerin açıldı.',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E1A),
      body: Stack(
        children: [
          _GoldGlow(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        _buildHero(),
                        const SizedBox(height: 28),
                        _buildFeatureList(),
                        const SizedBox(height: 28),
                        _buildPricingToggle(),
                        const SizedBox(height: 20),
                        _buildPricingCards(),
                        const SizedBox(height: 28),
                        _buildCTA(),
                        const SizedBox(height: 16),
                        _buildFineprint(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
            ),
          ),
          const Spacer(),
          const Text(
            'CodeBite Pro',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 38),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _shimmer,
          builder: (context, child) {
            return ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: const [
                  Color(0xFFFFD700),
                  Color(0xFFFFF59D),
                  Color(0xFFFFD700),
                ],
                stops: [
                  (_shimmer.value - 0.3).clamp(0.0, 1.0),
                  _shimmer.value.clamp(0.0, 1.0),
                  (_shimmer.value + 0.3).clamp(0.0, 1.0),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: child!,
            );
          },
          child: const Text(
            '✨ PRO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tüm dil derslerine sınırsız erişin.\nKodlama yolculuğunuzu hızlandırın.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white60,
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureList() {
    final features = [
      _Feature(
        icon: '🌐',
        title: '6 Programlama Dili',
        subtitle: 'Dart, Python, JS, Kotlin, Swift, SQL',
        color: const Color(0xFF6C63FF),
      ),
      _Feature(
        icon: '📚',
        title: 'Tüm Bölümlere Erişim',
        subtitle: 'Listeler, OOP, Algoritmalar ve daha fazlası',
        color: const Color(0xFF00BCD4),
      ),
      _Feature(
        icon: '🔥',
        title: 'Seri Koruması',
        subtitle: 'Bir gün kaçırsan da serini kaybetme',
        color: const Color(0xFFFF9800),
      ),
      _Feature(
        icon: '⚡',
        title: 'Sınırsız Dil Takibi',
        subtitle: 'Ücretsizde 2 dil limit — Pro\'da sınırsız',
        color: const Color(0xFFFFD700),
      ),
      _Feature(
        icon: '🏆',
        title: 'Özel Pro Rozeti',
        subtitle: 'Profilinde altın Pro rozeti görün',
        color: const Color(0xFFAB47BC),
      ),
      _Feature(
        icon: '📊',
        title: 'Detaylı İstatistikler',
        subtitle: 'Haftalık ilerleme ve performans raporları',
        color: const Color(0xFF58CC02),
      ),
    ];


    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.15)),
      ),
      child: Column(
        children: features
            .map((f) => _FeatureRow(feature: f))
            .toList(),
      ),
    );
  }

  Widget _buildPricingToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF3A3A5C)),
      ),
      child: Row(
        children: [
          _PriceToggleItem(
            label: 'Aylık',
            isActive: !_isYearly,
            onTap: () => setState(() => _isYearly = false),
            badge: null,
          ),
          _PriceToggleItem(
            label: 'Yıllık',
            isActive: _isYearly,
            onTap: () => setState(() => _isYearly = true),
            badge: '%37 İndirim',
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCards() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: _isYearly
          ? _PricingCard(
              key: const ValueKey('yearly'),
              period: 'Yıllık',
              price: '₺599,99',
              perMonth: 'aylık ₺50,00',
              saving: 'Yılda ₺359,89 tasarruf',
              isHighlighted: true,
            )
          : _PricingCard(
              key: const ValueKey('monthly'),
              period: 'Aylık',
              price: '₺79,99',
              perMonth: 'aylık ₺79,99',
              saving: null,
              isHighlighted: false,
            ),
    );
  }

  Widget _buildCTA() {
    // Mağazadan gelen gerçek fiyat (varsa)
    final price = _purchaseService.priceFor(
      _isYearly ? PurchaseService.kYearlyId : PurchaseService.kMonthlyId,
    );

    return Column(
      children: [
        GestureDetector(
          onTap: _isLoading ? null : _startPurchase,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: 58,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.black,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('✨', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        price != null
                            ? 'Başla — $price'
                            : '7 Gün Ücretsiz Başla',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        // Satın almaları geri yükle butonu
        GestureDetector(
          onTap: _isLoading ? null : _restorePurchases,
          child: Text(
            'Satın almaları geri yükle',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 12,
              decoration: TextDecoration.underline,
              decorationColor: Colors.white24,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFineprint() {
    return Column(
      children: [
        Text(
          'Kredi kartı gerekmez. İstediğin zaman iptal edebilirsin.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _fineprintLink('Gizlilik'),
            const Text(
              ' · ',
              style: TextStyle(color: Colors.white24, fontSize: 11),
            ),
            _fineprintLink('Kullanım Şartları'),
          ],
        ),
      ],
    );
  }

  Widget _fineprintLink(String label) {
    return Text(
      label,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.35),
        fontSize: 11,
        decoration: TextDecoration.underline,
        decorationColor: Colors.white24,
      ),
    );
  }
}

// ─── Gold Glow Background ─────────────────────────────────────────────────────

class _GoldGlow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -60,
      left: MediaQuery.of(context).size.width / 2 - 120,
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              const Color(0xFFFFD700).withValues(alpha: 0.12),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Feature Row ──────────────────────────────────────────────────────────────

class _Feature {
  final String icon;
  final String title;
  final String subtitle;
  final Color color;

  const _Feature({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

class _FeatureRow extends StatelessWidget {
  final _Feature feature;

  const _FeatureRow({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: feature.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(feature.icon,
                  style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  feature.subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle_rounded,
              color: feature.color, size: 18),
        ],
      ),
    );
  }
}

// ─── Pricing Toggle ───────────────────────────────────────────────────────────

class _PriceToggleItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final String? badge;

  const _PriceToggleItem({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 46,
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.black : Colors.white38,
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.black.withValues(alpha: 0.2)
                        : const Color(0xFF58CC02).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      color: isActive ? Colors.black : const Color(0xFF58CC02),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Pricing Card ─────────────────────────────────────────────────────────────

class _PricingCard extends StatelessWidget {
  final String period;
  final String price;
  final String perMonth;
  final String? saving;
  final bool isHighlighted;

  const _PricingCard({
    super.key,
    required this.period,
    required this.price,
    required this.perMonth,
    required this.saving,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighlighted
              ? const Color(0xFFFFD700).withValues(alpha: 0.5)
              : const Color(0xFF3A3A5C),
          width: isHighlighted ? 1.5 : 1,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.08),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  period,
                  style: TextStyle(
                    color: isHighlighted
                        ? const Color(0xFFFFD700)
                        : Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  price,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  perMonth,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (saving != null)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF58CC02).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color:
                        const Color(0xFF58CC02).withValues(alpha: 0.3)),
              ),
              child: Text(
                saving!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF58CC02),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
