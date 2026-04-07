import 'package:flutter/material.dart';
import 'package:sellappp/core/app_theme.dart';

class SettingsBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SettingsBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgDark,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.divider),
        ),
        child: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black87,
            size: 18,
          ),
          onPressed: onPressed ?? () => Navigator.maybePop(context),
        ),
      ),
    );
  }
}
