/// رمز العملة وخاناتها — مرآة لسجل الدول في `common/constants/countries.ts`.
class CurrencyInfo {
  const CurrencyInfo(this.symbol, this.decimals);

  final String symbol;
  final int decimals;
}

const _currencies = <String, CurrencyInfo>{
  'SAR': CurrencyInfo('ر.س', 2),
  'EGP': CurrencyInfo('ج.م', 2),
  'AED': CurrencyInfo('د.إ', 2),
  'KWD': CurrencyInfo('د.ك', 3),
  'QAR': CurrencyInfo('ر.ق', 2),
  'BHD': CurrencyInfo('د.ب', 3),
  'OMR': CurrencyInfo('ر.ع', 3),
  'JOD': CurrencyInfo('د.أ', 3),
  'IQD': CurrencyInfo('د.ع', 3),
  'LBP': CurrencyInfo('ل.ل', 2),
  'SYP': CurrencyInfo('ل.س', 2),
  'YER': CurrencyInfo('ر.ي', 2),
  'ILS': CurrencyInfo('₪', 2),
  'LYD': CurrencyInfo('د.ل', 3),
  'TND': CurrencyInfo('د.ت', 3),
  'DZD': CurrencyInfo('د.ج', 2),
  'MAD': CurrencyInfo('د.م', 2),
  'SDG': CurrencyInfo('ج.س', 2),
};

CurrencyInfo currencyOf(String? code) =>
    _currencies[code] ?? _currencies['SAR']!;
