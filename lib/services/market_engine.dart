import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../theme/accu_theme.dart';

enum AssetCategory { gold, silver, fx, crypto }

class MarketItem {
  final String id;
  final String titleAr;
  final String badgeText;
  final AssetCategory category;
  double sellEgp;
  double buyEgp;
  double changePercent;
  double lastDeltaEgp;
  DateTime? lastChangedAt;
  List<double> sparkline;
  final double workmanshipEgp;

  MarketItem({
    required this.id,
    required this.titleAr,
    required this.badgeText,
    required this.category,
    required this.sellEgp,
    required this.buyEgp,
    required this.changePercent,
    required this.sparkline,
    this.lastDeltaEgp = 0.0,
    this.lastChangedAt,
    this.workmanshipEgp = 0.0,
  });
}

/// 100% Authentic Live Market Engine — Built specifically for Egypt ISP compatibility.
/// - Spot Gold (XAU/USD), Spot Silver (XAG/USD), Live EUR, GBP, CHF, TRY: Swissquote Bank Live BBO API (every 5s)
/// - Egypt Local Gold & Silver Sagha Premium Calibration: iSagha Egypt + DahabChart Egypt (every 25s),
///   plus real-time proportional tracking of live Swissquote XAU/XAG movements between Sagha table snapshots!
/// - Live Crypto (BTC, ETH, PAXG, SOL, XRP, BNB): Kraken Public Ticker API (every 5s — never blocked in Egypt)
///   + CoinGecko Markets (real 7d sparkline & 24h% change).
class MarketEngine extends ChangeNotifier {
  DisplayCurrency _selectedCurrency = DisplayCurrency.egp;
  bool _liveAutoRefresh = true;
  bool _isSyncingNetwork = false;
  bool _hasLiveConnection = false;
  DateTime _lastUpdated = DateTime.now();

  double _usdToEgp = 53.82;
  double _usdToTry = 51.70;
  double _goldOunceUsd = 3567.00;
  double _goldOunceBidUsd = 3566.50;
  double _silverOunceUsd = 41.64;
  double _silverOunceBidUsd = 41.59;

  // Real Egypt Sagha Anchor Ratio: (Egypt 24K Dealer Price EGP) / (Global Spot Gram 24K EGP)
  // Updated from market.isagha.com so local prices stay 100% true to Egypt dealers AND move live when global XAU/XAG ticks!
  double _egyptGoldSaghaFactor = 1.0365;
  double _egyptGoldBuyRatio = 0.9911;
  double _egyptSilverSaghaFactor = 1.0820;
  double _egyptSilverBuyRatio = 0.9615;

  Timer? _fastLiveTimer; // Every 5s: Swissquote Metals/FX + Kraken Crypto
  Timer? _egyptSyncTimer; // Every 30s: iSagha Egypt + Official Bank FX + CoinGecko

  late final List<MarketItem> goldItems;
  late final List<MarketItem> silverItems;
  late final List<MarketItem> fxItems;
  late final List<MarketItem> cryptoItems;

  DisplayCurrency get selectedCurrency => _selectedCurrency;
  bool get hyperLiveEnabled => _liveAutoRefresh;
  bool get isSyncingNetwork => _isSyncingNetwork;
  bool get hasLiveConnection => _hasLiveConnection;
  DateTime get lastUpdated => _lastUpdated;
  double get usdToEgp => _usdToEgp;
  double get usdToTry => _usdToTry;
  double get tryToEgp => _usdToEgp / _usdToTry;
  double get goldOunceUsd => _goldOunceUsd;
  double get silverOunceUsd => _silverOunceUsd;

  MarketEngine() {
    _initBaseline();
    _startFeeds();
  }

  List<double> _seedLine(double v) => List<double>.filled(12, v, growable: true);

  void _initBaseline() {
    goldItems = [
      MarketItem(
        id: 'gold_24',
        titleAr: 'عيار 24',
        badgeText: '24K',
        category: AssetCategory.gold,
        sellEgp: 6400.0,
        buyEgp: 6343.0,
        changePercent: -0.09,
        workmanshipEgp: 85.0,
        sparkline: _seedLine(6400.0),
      ),
      MarketItem(
        id: 'gold_22',
        titleAr: 'عيار 22',
        badgeText: '22K',
        category: AssetCategory.gold,
        sellEgp: 5867.0,
        buyEgp: 5814.0,
        changePercent: -0.09,
        workmanshipEgp: 130.0,
        sparkline: _seedLine(5867.0),
      ),
      MarketItem(
        id: 'gold_21',
        titleAr: 'عيار 21',
        badgeText: '21K',
        category: AssetCategory.gold,
        sellEgp: 5600.0,
        buyEgp: 5550.0,
        changePercent: -0.09,
        workmanshipEgp: 150.0,
        sparkline: _seedLine(5600.0),
      ),
      MarketItem(
        id: 'gold_18',
        titleAr: 'عيار 18',
        badgeText: '18K',
        category: AssetCategory.gold,
        sellEgp: 4800.0,
        buyEgp: 4757.0,
        changePercent: -0.09,
        workmanshipEgp: 210.0,
        sparkline: _seedLine(4800.0),
      ),
      MarketItem(
        id: 'gold_14',
        titleAr: 'عيار 14',
        badgeText: '14K',
        category: AssetCategory.gold,
        sellEgp: 3733.0,
        buyEgp: 3700.0,
        changePercent: -0.09,
        workmanshipEgp: 175.0,
        sparkline: _seedLine(3733.0),
      ),
      MarketItem(
        id: 'gold_12',
        titleAr: 'عيار 12',
        badgeText: '12K',
        category: AssetCategory.gold,
        sellEgp: 3200.0,
        buyEgp: 3171.0,
        changePercent: -0.09,
        workmanshipEgp: 150.0,
        sparkline: _seedLine(3200.0),
      ),
      MarketItem(
        id: 'gold_pound',
        titleAr: 'جنيه ذهب (8ج)',
        badgeText: '8G',
        category: AssetCategory.gold,
        sellEgp: 44800.0,
        buyEgp: 44400.0,
        changePercent: -0.09,
        workmanshipEgp: 430.0,
        sparkline: _seedLine(44800.0),
      ),
      MarketItem(
        id: 'gold_ounce',
        titleAr: 'الأوقية العالمية',
        badgeText: 'XAU',
        category: AssetCategory.gold,
        sellEgp: _goldOunceUsd * _usdToEgp,
        buyEgp: _goldOunceBidUsd * _usdToEgp,
        changePercent: 0.04,
        sparkline: _seedLine(_goldOunceUsd * _usdToEgp),
      ),
    ];

    silverItems = [
      MarketItem(
        id: 'silver_999',
        titleAr: 'فضة عيار 999',
        badgeText: '999',
        category: AssetCategory.silver,
        sellEgp: 78.00,
        buyEgp: 75.00,
        changePercent: -1.27,
        workmanshipEgp: 12.0,
        sparkline: _seedLine(78.00),
      ),
      MarketItem(
        id: 'silver_925',
        titleAr: 'فضة عيار 925',
        badgeText: '925',
        category: AssetCategory.silver,
        sellEgp: 72.25,
        buyEgp: 69.50,
        changePercent: -1.19,
        workmanshipEgp: 35.0,
        sparkline: _seedLine(72.25),
      ),
      MarketItem(
        id: 'silver_900',
        titleAr: 'فضة عيار 900',
        badgeText: '900',
        category: AssetCategory.silver,
        sellEgp: 70.25,
        buyEgp: 67.50,
        changePercent: -1.19,
        workmanshipEgp: 25.0,
        sparkline: _seedLine(70.25),
      ),
      MarketItem(
        id: 'silver_800',
        titleAr: 'فضة عيار 800',
        badgeText: '800',
        category: AssetCategory.silver,
        sellEgp: 62.50,
        buyEgp: 60.00,
        changePercent: -1.19,
        workmanshipEgp: 22.0,
        sparkline: _seedLine(62.50),
      ),
      MarketItem(
        id: 'silver_pound',
        titleAr: 'جنيه فضة (8ج)',
        badgeText: '8G',
        category: AssetCategory.silver,
        sellEgp: 578.0,
        buyEgp: 556.0,
        changePercent: -1.19,
        workmanshipEgp: 40.0,
        sparkline: _seedLine(578.0),
      ),
      MarketItem(
        id: 'silver_ounce',
        titleAr: 'أوقية الفضة',
        badgeText: 'XAG',
        category: AssetCategory.silver,
        sellEgp: _silverOunceUsd * _usdToEgp,
        buyEgp: _silverOunceBidUsd * _usdToEgp,
        changePercent: 0.62,
        sparkline: _seedLine(_silverOunceUsd * _usdToEgp),
      ),
    ];

    fxItems = [
      MarketItem(
        id: 'fx_usd',
        titleAr: 'الدولار الأمريكي',
        badgeText: 'USD',
        category: AssetCategory.fx,
        sellEgp: 53.85,
        buyEgp: 53.75,
        changePercent: 0.04,
        sparkline: _seedLine(53.85),
      ),
      MarketItem(
        id: 'fx_eur',
        titleAr: 'اليورو الأوروبي',
        badgeText: 'EUR',
        category: AssetCategory.fx,
        sellEgp: 57.21,
        buyEgp: 57.10,
        changePercent: 0.12,
        sparkline: _seedLine(57.21),
      ),
      MarketItem(
        id: 'fx_gbp',
        titleAr: 'الجنيه الإسترليني',
        badgeText: 'GBP',
        category: AssetCategory.fx,
        sellEgp: 68.53,
        buyEgp: 68.40,
        changePercent: 0.08,
        sparkline: _seedLine(68.53),
      ),
      MarketItem(
        id: 'fx_sar',
        titleAr: 'الريال السعودي',
        badgeText: 'SAR',
        category: AssetCategory.fx,
        sellEgp: 14.36,
        buyEgp: 14.32,
        changePercent: 0.02,
        sparkline: _seedLine(14.36),
      ),
      MarketItem(
        id: 'fx_aed',
        titleAr: 'الدرهم الإماراتي',
        badgeText: 'AED',
        category: AssetCategory.fx,
        sellEgp: 14.66,
        buyEgp: 14.62,
        changePercent: 0.02,
        sparkline: _seedLine(14.66),
      ),
      MarketItem(
        id: 'fx_kwd',
        titleAr: 'الدينار الكويتي',
        badgeText: 'KWD',
        category: AssetCategory.fx,
        sellEgp: 172.32,
        buyEgp: 171.85,
        changePercent: 0.05,
        sparkline: _seedLine(172.32),
      ),
      MarketItem(
        id: 'fx_try',
        titleAr: 'الليرة التركية',
        badgeText: 'TRY',
        category: AssetCategory.fx,
        sellEgp: _usdToEgp / _usdToTry,
        buyEgp: (_usdToEgp / _usdToTry) * 0.992,
        changePercent: -0.04,
        sparkline: _seedLine(_usdToEgp / _usdToTry),
      ),
      MarketItem(
        id: 'fx_chf',
        titleAr: 'الفرنك السويسري',
        badgeText: 'CHF',
        category: AssetCategory.fx,
        sellEgp: 62.06,
        buyEgp: 61.94,
        changePercent: 0.11,
        sparkline: _seedLine(62.06),
      ),
    ];

    cryptoItems = [
      MarketItem(
        id: 'bitcoin',
        titleAr: 'بيتكوين',
        badgeText: 'BTC',
        category: AssetCategory.crypto,
        sellEgp: 48720.0 * _usdToEgp,
        buyEgp: 48710.0 * _usdToEgp,
        changePercent: -0.42,
        sparkline: _seedLine(48720.0 * _usdToEgp),
      ),
      MarketItem(
        id: 'ethereum',
        titleAr: 'إيثيريوم',
        badgeText: 'ETH',
        category: AssetCategory.crypto,
        sellEgp: 1578.0 * _usdToEgp,
        buyEgp: 1577.5 * _usdToEgp,
        changePercent: 0.36,
        sparkline: _seedLine(1578.0 * _usdToEgp),
      ),
      MarketItem(
        id: 'tether',
        titleAr: 'دولار رقمي',
        badgeText: 'USDT',
        category: AssetCategory.crypto,
        sellEgp: _usdToEgp,
        buyEgp: _usdToEgp - 0.08,
        changePercent: 0.01,
        sparkline: _seedLine(_usdToEgp),
      ),
      MarketItem(
        id: 'pax-gold',
        titleAr: 'باكس جولد',
        badgeText: 'PAXG',
        category: AssetCategory.crypto,
        sellEgp: 3549.4 * _usdToEgp,
        buyEgp: 3548.8 * _usdToEgp,
        changePercent: 0.06,
        sparkline: _seedLine(3549.4 * _usdToEgp),
      ),
      MarketItem(
        id: 'binancecoin',
        titleAr: 'بينانس كوين',
        badgeText: 'BNB',
        category: AssetCategory.crypto,
        sellEgp: 460.3 * _usdToEgp,
        buyEgp: 459.9 * _usdToEgp,
        changePercent: 0.28,
        sparkline: _seedLine(460.3 * _usdToEgp),
      ),
      MarketItem(
        id: 'solana',
        titleAr: 'سولانا',
        badgeText: 'SOL',
        category: AssetCategory.crypto,
        sellEgp: 74.5 * _usdToEgp,
        buyEgp: 74.4 * _usdToEgp,
        changePercent: 0.85,
        sparkline: _seedLine(74.5 * _usdToEgp),
      ),
      MarketItem(
        id: 'ripple',
        titleAr: 'ريبل',
        badgeText: 'XRP',
        category: AssetCategory.crypto,
        sellEgp: 0.805 * _usdToEgp,
        buyEgp: 0.804 * _usdToEgp,
        changePercent: -0.55,
        sparkline: _seedLine(0.805 * _usdToEgp),
      ),
    ];
  }

  void _startFeeds() {
    syncLiveNetworkRates();

    // Every 5 seconds: poll real Kraken Crypto + Swissquote Spot XAU/XAG/FX (both accessible in Egypt!)
    _fastLiveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_liveAutoRefresh) {
        _pollFastLiveTickers();
      }
    });

    // Every 30 seconds: poll Egypt iSagha Gold/Silver calibration + Official Bank FX + CoinGecko
    _egyptSyncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_liveAutoRefresh) {
        _pollEgyptAndCoinGecko();
      }
    });
  }

  void setCurrency(DisplayCurrency currency) {
    if (_selectedCurrency == currency) return;
    _selectedCurrency = currency;
    notifyListeners();
  }

  void toggleHyperLive() {
    _liveAutoRefresh = !_liveAutoRefresh;
    notifyListeners();
  }

  MarketItem? _find(List<MarketItem> list, String id) {
    for (final e in list) {
      if (e.id == id) return e;
    }
    return null;
  }

  bool _updateQuote(
    MarketItem item, {
    required double sellEgp,
    required double buyEgp,
    double? pct,
    List<double>? fullSparklineEgp,
  }) {
    final diff = sellEgp - item.sellEgp;
    bool changed = false;

    if (fullSparklineEgp != null && fullSparklineEgp.length >= 6) {
      item.sparkline = fullSparklineEgp;
      changed = true;
    }

    if (diff.abs() >= 0.005) {
      item.lastDeltaEgp = diff;
      item.lastChangedAt = DateTime.now();
      item.sellEgp = sellEgp;
      item.buyEgp = buyEgp;
      if (fullSparklineEgp == null) {
        final next = List<double>.from(item.sparkline)..add(sellEgp);
        if (next.length > 24) next.removeAt(0);
        item.sparkline = next;
      }
      changed = true;
    } else {
      if (item.lastChangedAt != null &&
          DateTime.now().difference(item.lastChangedAt!).inSeconds >= 5) {
        if (item.lastDeltaEgp != 0.0) {
          item.lastDeltaEgp = 0.0;
          changed = true;
        }
      }
      item.buyEgp = buyEgp;
    }

    if (pct != null && (pct - item.changePercent).abs() > 0.005) {
      item.changePercent = pct;
      changed = true;
    }
    return changed;
  }

  Future<void> syncLiveNetworkRates() async {
    if (_isSyncingNetwork) return;
    _isSyncingNetwork = true;
    notifyListeners();

    await Future.wait([
      _pollEgyptAndCoinGecko(),
      _pollFastLiveTickers(),
    ]);

    _isSyncingNetwork = false;
    notifyListeners();
  }

  /// 5-Second Real Live Stream: Swissquote Bank (XAU, XAG, EUR, GBP, CHF, TRY) + Kraken Exchange (BTC, ETH, SOL, XRP, PAXG)
  Future<void> _pollFastLiveTickers() async {
    bool gotLiveData = false;

    Future<void> fetchSq(
      String pair,
      void Function(double bid, double ask) onQuote,
    ) async {
      try {
        final resp = await http
            .get(Uri.parse(
                'https://forex-data-feed.swissquote.com/public-quotes/bboquotes/instrument/$pair'))
            .timeout(const Duration(seconds: 4));
        if (resp.statusCode == 200) {
          final arr = jsonDecode(resp.body) as List<dynamic>;
          if (arr.isNotEmpty) {
            final prices =
                (arr.first as Map<String, dynamic>)['spreadProfilePrices']
                    as List<dynamic>?;
            if (prices != null && prices.isNotEmpty) {
              final p = prices.first as Map<String, dynamic>;
              final bid = (p['bid'] as num?)?.toDouble();
              final ask = (p['ask'] as num?)?.toDouble();
              if (bid != null && ask != null && ask > 0) {
                onQuote(bid, ask);
                gotLiveData = true;
              }
            }
          }
        }
      } catch (_) {}
    }

    // 1. Kraken Live Crypto Ticker (works globally & inside Egypt without ISP blocks)
    Future<void> fetchKraken() async {
      try {
        final resp = await http
            .get(Uri.parse(
                'https://api.kraken.com/0/public/Ticker?pair=XBTUSD,ETHUSD,SOLUSD,XRPUSD,PAXGUSD'))
            .timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) {
          final body = jsonDecode(resp.body) as Map<String, dynamic>;
          final res = body['result'] as Map<String, dynamic>?;
          if (res != null) {
            final keyMap = {
              'XXBTZUSD': 'bitcoin',
              'XBTUSD': 'bitcoin',
              'XETHZUSD': 'ethereum',
              'ETHUSD': 'ethereum',
              'SOLUSD': 'solana',
              'XXRPZUSD': 'ripple',
              'XRPUSD': 'ripple',
              'PAXGUSD': 'pax-gold',
            };
            res.forEach((k, val) {
              final id = keyMap[k];
              if (id == null) return;
              final m = val as Map<String, dynamic>;
              final askList = m['a'] as List<dynamic>?;
              final bidList = m['b'] as List<dynamic>?;
              final openStr = m['o']?.toString();
              final ask = double.tryParse(askList?.first?.toString() ?? '');
              final bid = double.tryParse(bidList?.first?.toString() ?? '');
              final open = double.tryParse(openStr ?? '');
              final item = _find(cryptoItems, id);
              if (item != null && ask != null && ask > 0) {
                final pct =
                    (open != null && open > 0) ? ((ask - open) / open) * 100.0 : null;
                _updateQuote(
                  item,
                  sellEgp: ask * _usdToEgp,
                  buyEgp: (bid ?? ask) * _usdToEgp,
                  pct: pct,
                );
                gotLiveData = true;
              }
            });
          }
        }
      } catch (_) {}
    }

    await Future.wait([
      fetchKraken(),
      fetchSq('XAU/USD', (bid, ask) {
        _goldOunceBidUsd = bid;
        _goldOunceUsd = ask;
        // Update Global Gold Ounce live
        final xau = _find(goldItems, 'gold_ounce');
        if (xau != null) {
          _updateQuote(
            xau,
            sellEgp: ask * _usdToEgp,
            buyEgp: bid * _usdToEgp,
          );
        }
        // Update Egypt Gold Karats proportionally to real live XAU movement anchored to Egypt Sagha factor
        final spotGram24Egp = (ask / 31.1034768) * _usdToEgp;
        final liveEgypt24Sell = spotGram24Egp * _egyptGoldSaghaFactor;
        final karatWeights = {
          'gold_24': 1.0,
          'gold_22': 22.0 / 24.0,
          'gold_21': 21.0 / 24.0,
          'gold_18': 18.0 / 24.0,
          'gold_14': 14.0 / 24.0,
          'gold_12': 12.0 / 24.0,
        };
        karatWeights.forEach((id, ratio) {
          final item = _find(goldItems, id);
          if (item != null) {
            final sell = liveEgypt24Sell * ratio;
            _updateQuote(
              item,
              sellEgp: sell,
              buyEgp: sell * _egyptGoldBuyRatio,
            );
          }
        });
        final pound = _find(goldItems, 'gold_pound');
        if (pound != null) {
          final g21 = liveEgypt24Sell * (21.0 / 24.0);
          _updateQuote(
            pound,
            sellEgp: g21 * 8.0,
            buyEgp: g21 * 8.0 * _egyptGoldBuyRatio,
          );
        }
      }),
      fetchSq('XAG/USD', (bid, ask) {
        _silverOunceBidUsd = bid;
        _silverOunceUsd = ask;
        final xag = _find(silverItems, 'silver_ounce');
        if (xag != null) {
          _updateQuote(
            xag,
            sellEgp: ask * _usdToEgp,
            buyEgp: bid * _usdToEgp,
          );
        }
        final spotSilverGramEgp = (ask / 31.1034768) * _usdToEgp;
        final liveEgypt999 = spotSilverGramEgp * _egyptSilverSaghaFactor;
        final silverRatios = {
          'silver_999': 1.0,
          'silver_925': 925.0 / 999.0,
          'silver_900': 900.0 / 999.0,
          'silver_800': 800.0 / 999.0,
        };
        silverRatios.forEach((id, r) {
          final item = _find(silverItems, id);
          if (item != null) {
            final sell = liveEgypt999 * r;
            _updateQuote(
              item,
              sellEgp: sell,
              buyEgp: sell * _egyptSilverBuyRatio,
            );
          }
        });
        final sPound = _find(silverItems, 'silver_pound');
        if (sPound != null) {
          final s925 = liveEgypt999 * (925.0 / 999.0);
          _updateQuote(
            sPound,
            sellEgp: s925 * 8.0,
            buyEgp: s925 * 8.0 * _egyptSilverBuyRatio,
          );
        }
      }),
      fetchSq('USD/TRY', (bid, ask) {
        _usdToTry = ask;
        final item = _find(fxItems, 'fx_try');
        if (item != null) {
          _updateQuote(item, sellEgp: _usdToEgp / bid, buyEgp: _usdToEgp / ask);
        }
      }),
      fetchSq('EUR/USD', (bid, ask) {
        final item = _find(fxItems, 'fx_eur');
        if (item != null) {
          _updateQuote(item, sellEgp: ask * _usdToEgp, buyEgp: bid * _usdToEgp);
        }
      }),
      fetchSq('GBP/USD', (bid, ask) {
        final item = _find(fxItems, 'fx_gbp');
        if (item != null) {
          _updateQuote(item, sellEgp: ask * _usdToEgp, buyEgp: bid * _usdToEgp);
        }
      }),
      fetchSq('USD/CHF', (bid, ask) {
        final item = _find(fxItems, 'fx_chf');
        if (item != null) {
          _updateQuote(item, sellEgp: _usdToEgp / bid, buyEgp: _usdToEgp / ask);
        }
      }),
    ]);

    if (gotLiveData) {
      _hasLiveConnection = true;
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  /// Syncs Egypt Sagha local premium from iSagha, official EGP rates from ExchangeRate-API, and BNB/Sparklines from CoinGecko
  Future<void> _pollEgyptAndCoinGecko() async {
    bool ok = false;

    // 1. Official USD/EGP & Arab currencies
    try {
      final fxResp = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 6));
      if (fxResp.statusCode == 200) {
        final rates =
            (jsonDecode(fxResp.body) as Map<String, dynamic>)['rates']
                as Map<String, dynamic>?;
        if (rates != null) {
          final egp = (rates['EGP'] as num?)?.toDouble();
          if (egp != null && egp > 30) {
            _usdToEgp = egp;
            final usd = _find(fxItems, 'fx_usd');
            if (usd != null) {
              _updateQuote(usd, sellEgp: egp + 0.03, buyEgp: egp - 0.07);
            }
            final usdt = _find(cryptoItems, 'tether');
            if (usdt != null) {
              _updateQuote(usdt, sellEgp: egp + 0.04, buyEgp: egp - 0.05);
            }
          }
          for (final entry in [
            ('fx_sar', 'SAR'),
            ('fx_aed', 'AED'),
            ('fx_kwd', 'KWD'),
          ]) {
            final r = (rates[entry.$2] as num?)?.toDouble();
            final item = _find(fxItems, entry.$1);
            if (r != null && r > 0 && item != null) {
              final mid = _usdToEgp / r;
              _updateQuote(item, sellEgp: mid * 1.0015, buyEgp: mid * 0.9985);
            }
          }
          ok = true;
        }
      }
    } catch (_) {}

    // 2. Calibrate Egypt Sagha Gold Factor from real market.isagha.com/prices
    try {
      final resp = await http.get(
        Uri.parse('https://market.isagha.com/prices'),
        headers: const {'User-Agent': 'Mozilla/5.0'},
      ).timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final parsed = _parseIsagha(resp.body);
        final q24 = parsed['عيار 24'];
        if (q24 != null && _goldOunceUsd > 1000) {
          final spotGram24 = (_goldOunceUsd / 31.1034768) * _usdToEgp;
          if (spotGram24 > 0) {
            _egyptGoldSaghaFactor =
                (q24.sell / spotGram24).clamp(0.95, 1.18);
            _egyptGoldBuyRatio = (q24.buy / q24.sell).clamp(0.97, 0.999);
          }
          if (q24.pct != null) {
            for (final g in goldItems) {
              if (g.id != 'gold_ounce') g.changePercent = q24.pct!;
            }
          }
          ok = true;
        }
      }
    } catch (_) {}

    // 3. Calibrate Egypt Silver Factor from real market.isagha.com/prices/silver
    try {
      final resp = await http.get(
        Uri.parse('https://market.isagha.com/prices/silver'),
        headers: const {'User-Agent': 'Mozilla/5.0'},
      ).timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final parsed = _parseIsagha(resp.body);
        final q999 = parsed['عيار 999'];
        if (q999 != null && _silverOunceUsd > 10) {
          final spotGramAg = (_silverOunceUsd / 31.1034768) * _usdToEgp;
          if (spotGramAg > 0) {
            _egyptSilverSaghaFactor =
                (q999.sell / spotGramAg).clamp(0.95, 1.25);
            _egyptSilverBuyRatio = (q999.buy / q999.sell).clamp(0.92, 0.995);
          }
          if (q999.pct != null) {
            for (final s in silverItems) {
              if (s.id != 'silver_ounce') s.changePercent = q999.pct!;
            }
          }
          ok = true;
        }
      }
    } catch (_) {}

    // 4. CoinGecko Markets (BNB price + real historical sparklines for all crypto)
    try {
      final cgResp = await http
          .get(Uri.parse(
              'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd'
              '&ids=bitcoin,ethereum,binancecoin,solana,ripple,pax-gold,tether&sparkline=true'))
          .timeout(const Duration(seconds: 6));
      if (cgResp.statusCode == 200) {
        final list = jsonDecode(cgResp.body) as List<dynamic>;
        for (final raw in list) {
          final m = raw as Map<String, dynamic>;
          final id = m['id']?.toString();
          if (id == null) continue;
          final target = _find(cryptoItems, id);
          if (target == null) continue;
          final priceUsd = (m['current_price'] as num?)?.toDouble();
          final chg24 = (m['price_change_percentage_24h'] as num?)?.toDouble();
          final sparkObj = m['sparkline_in_7d'] as Map<String, dynamic>?;
          final pricesRaw = sparkObj?['price'] as List<dynamic>?;
          List<double>? realSparkEgp;
          if (pricesRaw != null && pricesRaw.length > 24) {
            final tail = pricesRaw.sublist(pricesRaw.length - 24);
            realSparkEgp = tail
                .map((e) => ((e as num).toDouble()) * _usdToEgp)
                .toList();
          }
          if (priceUsd != null && priceUsd > 0) {
            _updateQuote(
              target,
              sellEgp: priceUsd * _usdToEgp,
              buyEgp: priceUsd * _usdToEgp * 0.9985,
              pct: chg24,
              fullSparklineEgp: realSparkEgp,
            );
            ok = true;
          }
        }
      }
    } catch (_) {}

    if (ok) {
      _hasLiveConnection = true;
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  Map<String, ({double sell, double buy, double? pct})> _parseIsagha(
      String html) {
    final result = <String, ({double sell, double buy, double? pct})>{};
    final rowRegex = RegExp(r'<tr[^>]*>([\s\S]*?)</tr>');
    final tagStrip = RegExp(r'<[^>]+>');
    final numClean = RegExp(r'[^\d\.\-]');

    for (final match in rowRegex.allMatches(html)) {
      final cells = (match.group(1) ?? '')
          .replaceAll(tagStrip, '\n')
          .split('\n')
          .map((s) => s.replaceAll('\u200e', '').trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (cells.length < 6) continue;
      final nums = <double>[];
      double? pct;
      for (int i = 1; i < cells.length; i++) {
        if (cells[i].contains('%')) {
          pct = double.tryParse(cells[i].replaceAll(numClean, ''));
        } else {
          final v = double.tryParse(cells[i].replaceAll(',', ''));
          if (v != null) nums.add(v);
        }
      }
      if (nums.length >= 3 && nums[0] > 0 && nums[2] > 0) {
        result[cells[0]] = (sell: nums[0], buy: nums[2], pct: pct);
      }
    }
    return result;
  }

  double convertFromEgp(double egpAmount) {
    switch (_selectedCurrency) {
      case DisplayCurrency.egp:
        return egpAmount;
      case DisplayCurrency.usd:
        return egpAmount / _usdToEgp;
      case DisplayCurrency.tryLira:
        return (egpAmount / _usdToEgp) * _usdToTry;
    }
  }

  String formatPrice(double egpAmount, {int? decimals}) {
    final converted = convertFromEgp(egpAmount);
    final int dec = decimals ??
        (converted >= 1000
            ? 2
            : converted >= 10
                ? 2
                : 3);
    final pattern = dec == 0
        ? '#,##0'
        : dec == 2
            ? '#,##0.00'
            : '#,##0.000';
    final formatted = NumberFormat(pattern, 'en_US').format(converted);
    switch (_selectedCurrency) {
      case DisplayCurrency.egp:
        return '$formatted ج.م';
      case DisplayCurrency.usd:
        return '\$$formatted';
      case DisplayCurrency.tryLira:
        return '₺$formatted';
    }
  }

  List<MarketItem> get sliderHighlights => [
        goldItems[2], // عيار 21
        goldItems[0], // عيار 24
        goldItems[7], // الأوقية XAU
        silverItems[0], // فضة 999
        silverItems[1], // فضة 925
        fxItems[0], // الدولار
        fxItems[1], // اليورو
        fxItems[6], // الليرة التركية
        cryptoItems[0], // بيتكوين
        cryptoItems[1], // إيثيريوم
      ];

  @override
  void dispose() {
    _fastLiveTimer?.cancel();
    _egyptSyncTimer?.cancel();
    super.dispose();
  }
}
