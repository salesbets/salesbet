import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_button.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/profile/domain/entities/user_profile.dart';
import 'package:sales_bets/features/profile/presentation/providers/profile_provider.dart';

/// Screen for editing the user's profile information.
///
/// Features:
/// - Large tappable circular avatar at the top. Tapping opens the device
///   image picker (via `image_picker`).
/// - Display name [TextFormField] with validation.
/// - "Save" button that delegates to [ProfileController] to update
///   Firestore and upload the avatar to Firebase Storage.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();

  /// Local file path for a newly picked avatar image (null if unchanged).
  String? _pendingImagePath;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user?.displayName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ── Actions ───────────────────────────────────────────────────────────

  /// Opens the device gallery to pick a new avatar image.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (picked != null) {
      setState(() => _pendingImagePath = picked.path);
    }
  }

  /// Validates the form, uploads a new avatar if picked, updates the display
  /// name, and pops back on success.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(profileControllerProvider.notifier);
    final newName = _nameController.text.trim();

    // Upload avatar first if a new image was selected.
    if (_pendingImagePath != null) {
      await controller.updateAvatar(_pendingImagePath!);

      // Bail out early if the avatar upload failed.
      final avatarState = ref.read(profileControllerProvider);
      if (avatarState.errorMessage != null) {
        _showError(avatarState.errorMessage!);
        return;
      }
    }

    // Update display name.
    await controller.updateDisplayName(newName);

    if (!mounted) return;

    final state = ref.read(profileControllerProvider);
    if (state.isSuccess) {
      Navigator.of(context).pop();
    } else if (state.errorMessage != null) {
      _showError(state.errorMessage!);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: AppConstants.snackBarDuration,
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final controllerState = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Tappable Avatar ────────────────────────────────────
              GestureDetector(
                onTap: controllerState.isLoading ? null : _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _buildAvatarImage(user),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 18,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tap to change photo',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 36),

              // ── Display Name Field ─────────────────────────────────
              TextFormField(
                controller: _nameController,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Display Name',
                  labelStyle: const TextStyle(
                    color: AppColors.textTertiary,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.error),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 2,
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.textTertiary,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a display name';
                  }
                  if (value.trim().length < AppConstants.minDisplayNameLength) {
                    return 'Name must be at least '
                        '${AppConstants.minDisplayNameLength} characters';
                  }
                  if (value.trim().length > AppConstants.maxDisplayNameLength) {
                    return 'Name must be at most '
                        '${AppConstants.maxDisplayNameLength} characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 44),

              // ── Save Button ────────────────────────────────────────
              SbButton(
                label: 'Save',
                fullWidth: true,
                size: SbButtonSize.large,
                isLoading: controllerState.isLoading,
                onPressed: controllerState.isLoading ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Avatar helpers ──────────────────────────────────────────────────

  /// Resolves which image to show for the avatar:
  /// 1. Newly picked local file.
  /// 2. Existing network photo URL.
  /// 3. Initials fallback.
  Widget _buildAvatarImage(dynamic user) {
    if (_pendingImagePath != null) {
      return Image.file(
        File(_pendingImagePath!),
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildInitialsAvatar(user),
      );
    }

    if (user != null &&
        user.photoUrl != null &&
        (user.photoUrl as String).isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: user.photoUrl as String,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        placeholder: (_, __) => _buildInitialsAvatar(user),
        errorWidget: (_, __, ___) => _buildInitialsAvatar(user),
      );
    }

    return _buildInitialsAvatar(user);
  }

  Widget _buildInitialsAvatar(dynamic user) {
    final initials =
        user != null ? (user as dynamic).initials as String : '?';
    return Container(
      width: 120,
      height: 120,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
