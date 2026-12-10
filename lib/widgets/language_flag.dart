import 'package:flutter/material.dart';

class LanguageFlag extends StatelessWidget {
  final String countryCode;

  const LanguageFlag({
    super.key,
    required this.countryCode,
  });

  @override
  Widget build(BuildContext context) {
    final flag = countryCode.toUpperCase() == 'US' ? '🇺🇸' : '🇪🇹';
    return Semantics(
      label: '$countryCode flag',
      child: ExcludeSemantics(
        child: Text(
          flag,
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}
