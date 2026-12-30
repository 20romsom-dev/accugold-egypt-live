import 'package:flutter/material.dart';

class AccuColors {
  static const Color bgDeep = Color(0xFF07090D);
  static const Color bgSurface = Color(0xFF0F131B);
  static const Color bgCard = Color(0xFF141A25);
  static const Color bgCardElevated = Color(0xFF1B2332);

  static const Color goldPrimary = Color(0xFFE5B842);
  static const Color goldBright = Color(0xFFFFDF73);
  static const Color goldDeep = Color(0xFFB3841A);

  static const Color silverPrimary = Color(0xFFCBD5E1);
  static const Color silverBright = Color(0xFFF8FAFC);
  static const Color silverDeep = Color(0xFF64748B);

  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldBright = Color(0xFF34D399);
  static const Color crimson = Color(0xFFEF4444);
  static const Color crimsonBright = Color(0xFFF87171);

  static const Color cryptoAmber = Color(0xFFF7931A);
  static const Color cyanAccent = Color(0xFF38BDF8);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF8D66D), Color(0xFFD4AF37), Color(0xFF9F7514)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF64748B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [Color(0xFF34D399), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cryptoGradient = LinearGradient(
    colors: [Color(0xFFFFB347), Color(0xFFF7931A), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

enum DisplayCurrency {
  egp,
  usd,
  tryLira,
}

extension DisplayCurrencyExt on DisplayCurrency {
  String get code {
    switch (this) {
      case DisplayCurrency.egp:
        return 'EGP';
      case DisplayCurrency.usd:
        return 'USD';
      case DisplayCurrency.tryLira:
        return 'TRY';
    }
  }

  String get symbol {
    switch (this) {
      case DisplayCurrency.egp:
        return 'ج.م';
      case DisplayCurrency.usd:
        return '\$';
      case DisplayCurrency.tryLira:
        return '₺';
    }
  }

  String get labelAr {
    switch (this) {
      case DisplayCurrency.egp:
        return 'الجنيه المصري';
      case DisplayCurrency.usd:
        return 'الدولار الأمريكي';
      case DisplayCurrency.tryLira:
        return 'الليرة التركية';
    }
  }

  String get flag {
    switch (this) {
      case DisplayCurrency.egp:
        return '🇪🇬';
      case DisplayCurrency.usd:
        return '🇺🇸';
      case DisplayCurrency.tryLira:
        return '🇹🇷';
    }
  }
}
