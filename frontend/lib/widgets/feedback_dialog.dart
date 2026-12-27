import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';

class FeedbackDialog extends StatefulWidget {
  const FeedbackDialog({super.key});

  @override
  State<FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<FeedbackDialog> {
  int selectedRating = 0;
  final storage = const FlutterSecureStorage();
  final userService = UserService();

  @override
  void initState() {
    super.initState();
    _initializeRating();
  }

  Future<void> _initializeRating() async {
    String? userMobile = await storage.read(key: 'phone');
    if (userMobile != null) {
      final existingRating = await userService.getUserRating(userMobile);
      if (existingRating != null) {
        setState(() {
          selectedRating = existingRating;
        });
      }
    } else {
      Fluttertoast.showToast(msg: "User not found", backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.blueColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white30),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.face_2_rounded, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              "feedback_title".tr(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              "feedback_subtitle".tr(),
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final isSelected = index < selectedRating;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedRating = index + 1;
                    });
                  },
                  child: isSelected
                      ? ShaderMask(
                          shaderCallback: (bounds) {
                            return AppGradients.secondaryGradient.createShader(
                              Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                            );
                          },
                          child: const Icon(Icons.star, size: 40, color: Colors.white),
                        )
                      : const Icon(Icons.star_border, size: 50, color: Colors.white30),
                );
              }),
            ),
            const SizedBox(height: 20),
            buildGradientButton("rate_us".tr(), () async {
              String? userMobile = await storage.read(key: 'phone');
              if (userMobile == null) {
                Fluttertoast.showToast(msg: "user_not_found".tr(), backgroundColor: Colors.red);
                return;
              }

              final success = await userService.createAppRating(
                userMobile: userMobile,
                rating: selectedRating,
              );

              if (success) {
                Fluttertoast.showToast(msg: "thank_for_rating".tr() + "!", backgroundColor: Colors.green, gravity: ToastGravity.TOP,);
                Navigator.of(context).pop();
              } else {
                Fluttertoast.showToast(msg: "failed_rating".tr(), backgroundColor: Colors.red, gravity: ToastGravity.TOP,);
              }
            }),
            const SizedBox(height: 12),
            buildDarkButton("rate_us_on_playstore".tr(), () {
              Fluttertoast.showToast(
                msg: "Redirecting to playstore",
                backgroundColor: Colors.blueGrey,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget buildGradientButton(String text, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.secondaryGradient,
        borderRadius: BorderRadius.circular(30),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: onTap,
        child: Text(text),
      ),
    );
  }

  Widget buildDarkButton(String text, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1F1D2B),
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

