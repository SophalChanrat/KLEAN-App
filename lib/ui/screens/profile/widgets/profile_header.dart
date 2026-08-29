import 'dart:io';
import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String? avatarUrl; // remote URL
  final String? localAvatarPath; // local file path from image_picker
  final bool isSavingAvatar;
  final VoidCallback? onCameraPressed;

  const ProfileHeader({
    super.key,
    required this.name,
    this.avatarUrl,
    this.localAvatarPath,
    this.isSavingAvatar = false,
    this.onCameraPressed,
  });

  ImageProvider? get _imageProvider {
    if (localAvatarPath != null) return FileImage(File(localAvatarPath!));
    if (avatarUrl != null) return NetworkImage(avatarUrl!);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: KleanColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KleanSpacings.l,
            vertical: KleanSpacings.l,
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: KleanColors.inactive,
                    backgroundImage: _imageProvider,
                    child: _imageProvider == null
                        ? const Icon(
                            Icons.person,
                            size: 36,
                            color: KleanColors.textWhite,
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: isSavingAvatar ? null : onCameraPressed,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: KleanColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: KleanColors.primary,
                            width: 1,
                          ),
                        ),
                        child: isSavingAvatar
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: KleanColors.textPrimary,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt,
                                size: 14,
                                color: KleanColors.textPrimary,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: KleanSpacings.m),
              Text(
                name,
                style: KleanTextStyles.heading.copyWith(
                  fontWeight: FontWeight.bold,
                  color: KleanColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
