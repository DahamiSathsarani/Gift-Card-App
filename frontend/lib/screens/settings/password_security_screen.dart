import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PasswordSecurityScreen extends StatefulWidget {
  const PasswordSecurityScreen({super.key});

  @override
  State<PasswordSecurityScreen> createState() => _PasswordSecurityScreenState();
}

class _PasswordSecurityScreenState extends State<PasswordSecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _biometricEnabled = false;
  bool _obscureText = true;
  bool _passwordsMatch = true;
  String _currentEditingField = '';
  
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  final TextEditingController _currentPwController = TextEditingController();
  final TextEditingController _newPwController = TextEditingController();
  final TextEditingController _confirmPwController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isEnabled = await secureStorage.read(key: 'biometric_enabled');

      setState(() {
        _biometricEnabled = canCheckBiometrics && isEnabled == 'true';
      });
    } on PlatformException catch (e) {
      print("Biometric check failed: $e");
    }
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    final strongPasswordRegExp = RegExp(
        r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$');
    if (!strongPasswordRegExp.hasMatch(value)) {
      return 'Password must be at least 8 characters,\ninclude upper, lower, number & special character';
    }
    return null;
  }

  void _savePasswordChange() async {
    if (_formKey.currentState!.validate()) {
      final phone = await secureStorage.read(key: 'phone');
      final token = await secureStorage.read(key: 'access_token');

      if (phone == null || token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('auth_error'.tr())),
        );
        return;
      }

      final success = await UserService().updatePassword(
        phone,
        _currentPwController.text,
        _newPwController.text,
      );

      if (success) {
        AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.scale,
        title: 'Success',
        desc: '${'password'.tr()} ${'changed'.tr()} ${'successfully'.tr()}',
        btnOkOnPress: () {
          _currentPwController.clear();
          _newPwController.clear();
          _confirmPwController.clear();
          setState(() {
            _passwordsMatch = true;
          });
        },
      ).show();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('pw_change_failed'.tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('pw_security'.tr()),
        backgroundColor: AppColors.blackColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                  value: _biometricEnabled,
                  title: Text('enable'.tr() + ' ' + 'biometrics'.tr(),
                      style: TextStyle(color: Colors.white)),
                  onChanged: (value) async {
                    if (value) {
                      final auth = LocalAuthentication();
                      bool canAuth = await auth.canCheckBiometrics;
                      if (canAuth) {
                        await secureStorage.write(
                            key: 'biometric_enabled', value: 'true');
                        final phone = await secureStorage.read(key: 'phone');
                        final token = await secureStorage.read(key: 'access_token');

                        if (phone != null && token != null) {
                          await secureStorage.write(
                              key: 'biometric_phone', value: phone);
                          await secureStorage.write(
                              key: 'biometric_token', value: token);
                        }
                      }
                    } else {
                      await secureStorage.delete(key: 'biometric_enabled');
                      await secureStorage.delete(key: 'biometric_phone');
                      await secureStorage.delete(key: 'biometric_token');
                    }
                    setState(() {
                      _biometricEnabled = value;
                    });
                  }),
              const SizedBox(height: 50),
              Text('change'.tr() + ' ' + 'password'.tr(),
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildPasswordField(_currentPwController,
                        ('current'.tr() + ' ' + 'password'.tr())),
                    _buildPasswordField(
                        _newPwController, ('new'.tr() + ' ' + 'password'.tr())),
                    _buildPasswordField(_confirmPwController,
                        ('confirm'.tr() + ' ' + 'password'.tr())),
                    const SizedBox(height: 20),
                    GradientButton(
                      text: 'save'.tr(),
                      onPressed: () {
                        _savePasswordChange();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String label) {
    bool isConfirmField = label == ('confirm'.tr() + ' ' + 'password'.tr());
    bool isNewPasswordField = label == ('new'.tr() + ' ' + 'password'.tr());

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: _obscureText,
        style: const TextStyle(color: Colors.white),
        onChanged: (value) {
          setState(() {
            _currentEditingField = label;
            if (isConfirmField) {
              _passwordsMatch = _confirmPwController.text == _newPwController.text;
            }
          });
          _formKey.currentState!.validate();
        },
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white),
          filled: true,
          fillColor: const Color(0xFF1D1B2E),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureText ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          ),
          errorText:
              isConfirmField && !_passwordsMatch ? 'pw_not_match'.tr() : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
       validator: (value) {
        if (_currentEditingField != label) {
          return null;
        }

        if (value == null || value.isEmpty) {
          return '${'please'.tr()} ${'enter'.tr()} $label';
        }

        if (isNewPasswordField) {
          return _validatePassword(value);
        }

        if (isConfirmField && value != _newPwController.text) {
          return 'pw_not_match'.tr();
        }

        return null;
      },
      ),
    );
  }
}
