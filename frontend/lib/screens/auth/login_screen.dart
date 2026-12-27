import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/enums/otp_verify_type.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:frontend/widgets/gradient_text.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/widgets/phone_field.dart';
import 'package:local_auth/local_auth.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LocalAuthentication auth;
  bool rememberMe = false;
  bool _obscureText = true;
  String _completePhoneNumber = '';
  bool _isAuthenticating = false;
  bool _isLoading = false;

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    auth = LocalAuthentication();
    _checkBiometricSupportAndPreference();
  }

  Future<void> _checkBiometricSupportAndPreference() async {
    bool isSupported = await auth.isDeviceSupported();
    String? biometricEnabled =
        await secureStorage.read(key: 'biometric_enabled');

    if (isSupported && biometricEnabled == 'true') {
      Future.delayed(const Duration(milliseconds: 500), () {
        _authenticate();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        exit(0); 
        return false; 
      },
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.primaryGradient,
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset('assets/logo white.png', width: 80, height: 80),
                      Text(
                        'welcome_back'.tr(),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Text(
                            'dont_have_acc'.tr(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 5),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                  context, 
                                  AppRoutes.mobileVerify,
                                  arguments: OTPVerifyPageType.createAccount);
                            },
                            child: GradientText(
                              text: 'signup'.tr(),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                              gradient: AppGradients.secondaryGradient,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AppCustomPhoneInputField(
                        hintText: 'Phone number',
                        controller: _phoneController,
                        onChanged: (value) {
                          _completePhoneNumber = value.completeNumber;
                        },
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscureText,
                        decoration: InputDecoration(
                          labelText: 'password'.tr(),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureText
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureText = !_obscureText;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.mobileVerify,
                                arguments: OTPVerifyPageType.forgotPassword,
                              );
                            },
                            child: Text(
                              'forgot_password'.tr(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      GradientButton(
                        text: 'login'.tr(),
                        onPressed: _handleLogin,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      
            // Biometric auth blur overlay
            if (_isAuthenticating)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                ),
              ),
      
            // Loading spinner overlay
            if (_isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black45,
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _authenticate() async {
    try {
      setState(() => _isAuthenticating = true);

      bool authenticated = await auth.authenticate(
        localizedReason:
            "Place your finger on the fingerprint scanner to log in",
        options:
            const AuthenticationOptions(stickyAuth: true, biometricOnly: false,),
      );

      if (authenticated) {
        final token = await secureStorage.read(key: 'access_token');
        final phone = await secureStorage.read(key: 'phone');

        if (token != null && phone != null) {
          Fluttertoast.showToast(
            msg: "Login successful!",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.green,
            textColor: Colors.white,
            fontSize: 16.0,
          );
          Navigator.pushNamed(context, AppRoutes.dashboard);
        } else {
          Fluttertoast.showToast(
            msg: "No saved credentials. Please login first.",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.orange,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      }

    } on PlatformException catch (e) {
      Fluttertoast.showToast(
        msg: 'Biometric login failed: ${e.message}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } finally {
      setState(() => _isAuthenticating = false);
    }
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);

    try {
      final phoneNumber = _completePhoneNumber;
      final password = _passwordController.text;

      final data = await UserService().loginUser(phoneNumber, password);
      final token = data['access_token'];

      if (token != null) {
        await secureStorage.write(key: 'phone', value: phoneNumber);
        await secureStorage.write(key: 'access_token', value: token);

        Fluttertoast.showToast(
          msg: "Login successful!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.pushNamed(context, AppRoutes.dashboard);
      } else {
        throw Exception('Token not found in response');
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: e.toString().contains('404')
            ? 'User not found.'
            : e.toString().contains('401')
                ? 'Invalid password.'
                : 'An unexpected error occurred. Please try again.',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
