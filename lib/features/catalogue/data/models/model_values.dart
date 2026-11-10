/// Value clean-up shared by the catalogue DTOs (spec 005, data-model §1).
library;

/// [value] trimmed, or null when it is null or blank: the screens leave a
/// missing value out instead of showing an empty line (FR-003).
String? trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// [amount] as text without a trailing `.0` (7000.0 → "7000", 2750.5 →
/// "2750.5"), or null.
String? amountText(num? amount) {
  if (amount == null) return null;
  return amount == amount.truncate()
      ? amount.toInt().toString()
      : amount.toString();
}
