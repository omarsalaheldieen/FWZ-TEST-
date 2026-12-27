extension Masking on String {
  String maskEmail() {
    if (!contains('@')) return this;

    final parts = split('@');
    final name = parts[0];
    final domain = parts[1];

    if (name.length <= 2) return '*@$domain';

    final visible = name.substring(0, 2);
    final masked = '*' * (name.length - 2);

    return '$visible$masked@$domain';
  }

  String maskPhone() {
    if (length <= 4) return '*' * length;

    final visibleStart = substring(0, 3);
    final visibleEnd = substring(length - 2);
    final maskedMiddle = '*' * (length - 5);

    return '$visibleStart$maskedMiddle$visibleEnd';
  }
}
