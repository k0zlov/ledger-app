typedef InvalidField = Never Function(String field, String message);

final _iconPattern = RegExp(r'^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$');
final _colorPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

String validateName(String value, InvalidField invalid) {
  final name = value.trim();
  if (name.isEmpty || name.runes.length > 100 || name.contains('\u0000')) {
    invalid('name', 'Enter a non-empty name of at most 100 characters.');
  }
  return name;
}

String validateIcon(String value, InvalidField invalid) {
  if (value.length > 64 || !_iconPattern.hasMatch(value)) {
    invalid('icon', 'Use a lowercase icon identifier such as shopping_cart.');
  }
  return value;
}

String validateColor(String value, InvalidField invalid) {
  final color = value.trim();
  if (!_colorPattern.hasMatch(color)) {
    invalid('color', 'Use a hexadecimal color in #RRGGBB format.');
  }
  return color.toUpperCase();
}
