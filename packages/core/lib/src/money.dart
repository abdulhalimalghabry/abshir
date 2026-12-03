import 'package:meta/meta.dart';

/// Currencies Abshir operates in. Amounts are always integer minor units
/// (KES cents, ETB santim). Never use doubles for money.
enum Currency {
  kes('KES', 100),
  etb('ETB', 100);

  const Currency(this.code, this.minorPerMajor);
  final String code;
  final int minorPerMajor;

  static Currency fromCode(String code) => Currency.values.firstWhere((c) => c.code == code.toUpperCase());
}

@immutable
class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);
  const Money.zero(this.currency) : minor = 0;
  factory Money.major(int major, Currency currency) => Money(major * currency.minorPerMajor, currency);

  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;

  Money operator +(Money other) {
    _same(other);
    return Money(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _same(other);
    return Money(minor - other.minor, currency);
  }

  Money operator *(int factor) => Money(minor * factor, currency);

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  /// Percentage of this amount, rounded half-up to the minor unit.
  Money percent(num pct) => Money((minor * pct / 100).round(), currency);

  Money clampMin(Money floor) => minor < floor.minor ? floor : this;

  void _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Currency mismatch: ${currency.code} vs ${other.currency.code}');
    }
  }

  /// "KES 1,450" or "KES 1,450.50" (decimals only when non-zero).
  String format() {
    final neg = minor < 0;
    final abs = minor.abs();
    final major = abs ~/ currency.minorPerMajor;
    final rest = abs % currency.minorPerMajor;
    final digits = major.toString();
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
      grouped.write(digits[i]);
    }
    final cents = rest == 0 ? '' : '.${rest.toString().padLeft(2, '0')}';
    return '${neg ? '−' : ''}${currency.code} $grouped$cents';
  }

  @override
  int compareTo(Money other) {
    _same(other);
    return minor.compareTo(other.minor);
  }

  @override
  bool operator ==(Object other) => other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => format();
}
