import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/enums/otp_verify_type.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/routes/routes.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  final _storage = const FlutterSecureStorage();

  Future<void> _checkUserState(BuildContext context) async {
    final phone = await _storage.read(key: 'phone');
    final isRegistered = await _storage.read(key: 'isRegistered');
    final lang = await _storage.read(key: 'langCode');

    await Future.delayed(const Duration(seconds: 2)); 

    if (lang == null) {
      Navigator.pushReplacementNamed(context, AppRoutes.languageSelector);
    } else {
      if (phone == null) {
        Navigator.pushReplacementNamed(context, AppRoutes.mobileVerify, arguments: OTPVerifyPageType.createAccount);
      } else if (isRegistered != 'true') {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _checkUserState(context); 

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.secondaryGradient,
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/logo white.png', width: 70, height: 70),
              const SizedBox(width: 20),
              Image.asset('assets/logo name.png', width: 150, height: 150),
            ],
          ),
        ),
      ),
    );
  }
}
