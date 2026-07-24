import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'storage_service.dart';

/// App Store & Google Play abonelik yöneticisi.
///
/// Ürün ID'leri her iki mağazada da tanımlanmalıdır:
///   - App Store Connect → Subscriptions
///   - Google Play Console → Subscriptions
///
/// Test için:
///   - iOS: Sandbox test account oluştur
///   - Android: Internal testing track'e ekle
class PurchaseService {
  // ─── Ürün ID'leri ──────────────────────────────────────────────────────────
  // ⚠️ Bu ID'ler App Store Connect ve Google Play Console'da
  //    birebir aynı olmalı!
  static const String kMonthlyId = 'codebite_pro_monthly';
  static const String kYearlyId = 'codebite_pro_yearly';
  static const Set<String> _productIds = {kMonthlyId, kYearlyId};

  // ─── State ─────────────────────────────────────────────────────────────────
  final StorageService _storage;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  List<ProductDetails> _products = [];
  List<ProductDetails> get products => _products;

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  // Dışarıdan dinlenebilecek stream
  final StreamController<PurchaseResult> _resultController =
      StreamController<PurchaseResult>.broadcast();
  Stream<PurchaseResult> get purchaseResults => _resultController.stream;

  PurchaseService(this._storage);

  // ─── Initialization ──────────────────────────────────────────────────────

  Future<void> initialize() async {
    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) {
      debugPrint('[PurchaseService] Store not available');
      return;
    }

    // Satın alma stream'ini dinle
    _purchaseSubscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (error) {
        debugPrint('[PurchaseService] Stream error: $error');
        _resultController.add(PurchaseResult.error('Bağlantı hatası: $error'));
      },
    );

    await _loadProducts();
  }

  // ─── Ürün Yükleme ────────────────────────────────────────────────────────

  Future<void> _loadProducts() async {
    final response = await _iap.queryProductDetails(_productIds);

    if (response.error != null) {
      debugPrint('[PurchaseService] Product query error: ${response.error}');
      return;
    }

    if (response.productDetails.isEmpty) {
      debugPrint('[PurchaseService] No products found. '
          'Check product IDs in store console.');
      return;
    }

    _products = response.productDetails;
    debugPrint('[PurchaseService] Loaded ${_products.length} products');
  }

  // ─── Satın Alma ──────────────────────────────────────────────────────────

  /// Belirtilen ürünü satın alır.
  /// [productId]: kMonthlyId veya kYearlyId
  Future<void> buy(String productId) async {
    if (!_isAvailable) {
      _resultController.add(PurchaseResult.error('Mağaza kullanılamıyor.'));
      return;
    }

    final product = _products.firstWhere(
      (p) => p.id == productId,
      orElse: () => throw StateError('Ürün bulunamadı: $productId'),
    );

    final purchaseParam = PurchaseParam(productDetails: product);

    try {
      // Abonelik satın alma
      await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint('[PurchaseService] Buy error: $e');
      _resultController.add(PurchaseResult.error('Satın alma başlatılamadı.'));
    }
  }

  // ─── Satın Alma Güncelleme Handler ────────────────────────────────────────

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _resultController.add(PurchaseResult.pending());
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _handleSuccessfulPurchase(purchase);
          break;

        case PurchaseStatus.error:
          _resultController.add(
            PurchaseResult.error(
              purchase.error?.message ?? 'Satın alma başarısız.',
            ),
          );
          break;

        case PurchaseStatus.canceled:
          _resultController.add(PurchaseResult.cancelled());
          break;
      }

      // Gerekli teslim onayı — her iki mağaza da bekler
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _handleSuccessfulPurchase(PurchaseDetails purchase) async {
    // Premium'u aktif et
    await _storage.setPremium(true);

    // Satın alma sırasında canları doldur + shield ver
    final stats = _storage.loadUserStats();
    final now = DateTime.now();
    final thisMonth =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    await _storage.saveUserStats(
      stats.copyWith(
        hearts: 5,
        streakShieldsLeft: 2,
        lastShieldResetMonth: thisMonth,
      ),
    );

    _resultController.add(PurchaseResult.success(purchase.productID));
    debugPrint('[PurchaseService] Purchase successful: ${purchase.productID}');
  }

  // ─── Satın Almaları Geri Yükle ───────────────────────────────────────────

  /// Kullanıcının mevcut aboneliğini geri yükler (iOS zorunlu kılar bunu).
  Future<void> restorePurchases() async {
    if (!_isAvailable) return;
    await _iap.restorePurchases();
  }

  // ─── Fiyat Bilgisi ───────────────────────────────────────────────────────

  /// Ürünün mağazadan gelen fiyat stringini döndürür (₺79,99 gibi).
  String? priceFor(String productId) {
    try {
      return _products
          .firstWhere((p) => p.id == productId)
          .price;
    } catch (_) {
      return null;
    }
  }

  // ─── Dispose ─────────────────────────────────────────────────────────────

  void dispose() {
    _purchaseSubscription?.cancel();
    _resultController.close();
  }
}

// ─── Purchase Result ──────────────────────────────────────────────────────────

sealed class PurchaseResult {
  const PurchaseResult();

  factory PurchaseResult.success(String productId) =
      PurchaseSuccess;
  factory PurchaseResult.error(String message) = PurchaseError;
  factory PurchaseResult.pending() = PurchasePending;
  factory PurchaseResult.cancelled() = PurchaseCancelled;
}

class PurchaseSuccess extends PurchaseResult {
  final String productId;
  const PurchaseSuccess(this.productId);
}

class PurchaseError extends PurchaseResult {
  final String message;
  const PurchaseError(this.message);
}

class PurchasePending extends PurchaseResult {
  const PurchasePending();
}

class PurchaseCancelled extends PurchaseResult {
  const PurchaseCancelled();
}
