import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';

class AvatarSelector {
  /// Directly triggers the gallery picker and subsequent cropping flow.
  static Future<void> pickImageFromGallery(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final playerData = context.read<PlayerDataManager>();

    try {
      debugPrint('DEBUG: [PICKER] Opening gallery...');

      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image == null) {
        debugPrint('DEBUG: [PICKER] No image was selected.');
        return;
      }

      debugPrint('DEBUG: [PICKER] Selected: ${image.path}');

      if (!context.mounted) return;

      // Small delay to ensure smooth transition
      await Future.delayed(const Duration(milliseconds: 300));

      debugPrint('DEBUG: [CROPPER] Attempting to launch UI...');

      // Use the simplest possible call to trigger the native activity
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'CROP AVATAR',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: playerData.jobColor,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            cropStyle: CropStyle.circle,
            backgroundColor: Colors.black,
            cropFrameColor: playerData.jobColor,
            showCropGrid: false,
          ),
          IOSUiSettings(
            title: 'CROP AVATAR',
            aspectRatioLockEnabled: true,
            cropStyle: CropStyle.circle,
          ),
        ],
      );

      if (croppedFile != null) {
        debugPrint('DEBUG: [SUCCESS] Path: ${croppedFile.path}');
        playerData.updateProfileImage(croppedFile.path);
      } else {
        debugPrint('DEBUG: [CROPPER] No file returned. Applying original.');
        playerData.updateProfileImage(image.path);
      }
    } catch (e) {
      debugPrint('DEBUG: [ERROR] Gallery-Crop Exception: $e');
      // If everything fails, use the original image so the user isn't stuck
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e. Applied original image.')),
        );
      }
    }
  }

  /// Grid view for character avatars (Secondary option)
  static void showCharacterGrid(BuildContext context) {
    final playerData = context.read<PlayerDataManager>();
    final jobColor = playerData.jobColor;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Avatar Selection',
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: Dialog(
            backgroundColor: const Color(0xFF050A0A),
            insetPadding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: jobColor, width: 2),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'AVATAR SELECTION',
                    style: TextStyle(
                      color: jobColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      shadows: [Shadow(color: jobColor, blurRadius: 10)],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: GridView.builder(
                      shrinkWrap: true,
                      itemCount: playerData.availableAvatars.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 0.8,
                          ),
                      itemBuilder: (context, index) {
                        final character = playerData.availableAvatars[index];
                        final bool isLocked =
                            playerData.level < character.unlockLevel;

                        return GestureDetector(
                          onTap: isLocked
                              ? null
                              : () {
                                  playerData.updateAvatarAsset(
                                    character.assetPath,
                                  );
                                  Navigator.pop(context);
                                },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black,
                              border: Border.all(
                                color: isLocked
                                    ? Colors.white10
                                    : jobColor.withValues(alpha: 0.5),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Stack(
                              children: [
                                Column(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(8),
                                            ),
                                        child: ColorFiltered(
                                          colorFilter: isLocked
                                              ? const ColorFilter.matrix([
                                                  0.2126,
                                                  0.7152,
                                                  0.0722,
                                                  0,
                                                  0,
                                                  0.2126,
                                                  0.7152,
                                                  0.0722,
                                                  0,
                                                  0,
                                                  0.2126,
                                                  0.7152,
                                                  0.0722,
                                                  0,
                                                  0,
                                                  0,
                                                  0,
                                                  0,
                                                  1,
                                                  0,
                                                ])
                                              : const ColorFilter.mode(
                                                  Colors.transparent,
                                                  BlendMode.multiply,
                                                ),
                                          child: Image.asset(
                                            character.assetPath,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        character.name.toUpperCase(),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: isLocked
                                              ? Colors.grey
                                              : Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (isLocked)
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.lock,
                                            color: Colors.amber,
                                            size: 30,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'LVL ${character.unlockLevel}',
                                            style: const TextStyle(
                                              color: Colors.amber,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
