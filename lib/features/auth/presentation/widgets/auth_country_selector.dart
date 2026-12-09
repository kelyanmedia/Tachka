import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../theme/auth_theme.dart';

/// Flag + chevron only. Tapping opens the country picker.
/// Dial code is shown separately and is not part of this tap target.
class AuthCountrySelector extends StatelessWidget {
  const AuthCountrySelector({
    super.key,
    required this.isoCode,
    required this.onTap,
  });

  final IsoCode isoCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  width: 28,
                  height: 20,
                  child: OverflowBox(
                    maxWidth: 28,
                    maxHeight: 28,
                    alignment: Alignment.center,
                    child: CircleFlag(isoCode.name, size: 28),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AuthTheme.iconColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
