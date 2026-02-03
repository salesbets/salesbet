import 'package:flutter/material.dart';
import 'package:sales_bets/core/constants/app_constants.dart';

/// Supported social sign-in providers.
enum SocialProvider {
  google,
}

/// A reusable outlined button for social/third-party sign-in.
///
/// Displays the provider icon alongside "Continue with {Provider}"
/// text and handles the loading state with a circular progress
/// indicator.
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    required this.provider,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final SocialProvider provider;
  final VoidCallback? onPressed;
  final bool isLoading;

  String get _label {
    switch (provider) {
      case SocialProvider.google:
        return 'Continue with Google';
    }
  }

  Widget _buildIcon() {
    switch (provider) {
      case SocialProvider.google:
        // Material-native fallback. When the project includes the Google
        // SVG icon (AssetPaths.icGoogle) this can be swapped for an
        // SvgPicture.asset call.
        return SizedBox(
          width: 20,
          height: 20,
          child: Image.network(
            'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
            errorBuilder: (_, __, ___) => const Icon(
              Icons.g_mobiledata,
              size: 24,
              color: Colors.white,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: colorScheme.outline.withOpacity(0.5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AppConstants.buttonBorderRadius),
          ),
          foregroundColor: colorScheme.onSurface,
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colorScheme.onSurface,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildIcon(),
                  const SizedBox(width: 12),
                  Text(
                    _label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
