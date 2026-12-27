import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/custom_dob_dropdown.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfileSetupPage extends StatefulWidget {
  final String phoneNumber;
  ProfileSetupPage({required this.phoneNumber});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditable = true;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    final nameRegExp = RegExp(r"^[a-zA-Z'-]+$");
    if (!nameRegExp.hasMatch(value.trim())) {
      return 'Only letters, hyphens and apostrophes are allowed';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegExp = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegExp.hasMatch(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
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

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _firstNameController.addListener(() {
      final error = _validateName(_firstNameController.text);
      if (error != _firstNameError) {
        setState(() {
          _firstNameError = error;
        });
      }
    });

    _lastNameController.addListener(() {
      final error = _validateName(_lastNameController.text);
      if (error != _lastNameError) {
        setState(() {
          _lastNameError = error;
        });
      }
    });

    _emailController.addListener(() {
      final error = _validateEmail(_emailController.text);
      if (error != _emailError) {
        setState(() {
          _emailError = error;
        });
      }
    });

    _passwordController.addListener(() {
      final error = _validatePassword(_passwordController.text);
      if (error != _passwordError) {
        setState(() {
          _passwordError = error;

          if (_confirmPasswordController.text.isNotEmpty &&
              _passwordController.text != _confirmPasswordController.text) {
            _confirmPasswordError = 'Passwords do not match';
          } else {
            _confirmPasswordError = null;
          }
        });
      }
    });

    _confirmPasswordController.addListener(() {
      setState(() {
        if (_passwordController.text != _confirmPasswordController.text) {
          _confirmPasswordError = 'Passwords do not match';
        } else {
          _confirmPasswordError = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('profile_setup'.tr()),
        backgroundColor: AppColors.blueColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.disabled,
            child: ListView(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!)
                        : AssetImage('assets/default_avatar.png') as ImageProvider,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 140,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            size: 18,
                            color: Colors.white, 
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Center(
                  child: Text(
                    widget.phoneNumber,
                    style: const TextStyle(
                      color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 20),

                Text(
                  'first'.tr() + ' ' + 'name'.tr(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _firstNameController,
                  readOnly: !_isEditable,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    hintText:
                        'enter'.tr() + ' ' + 'first'.tr() + ' ' + 'name'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    errorText: _firstNameError,
                    errorMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 20),
                
                Text(
                  'last'.tr() + ' ' + 'name'.tr(),
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _lastNameController,
                  readOnly: !_isEditable,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    hintText:
                        'enter'.tr() + ' ' + 'last'.tr() + ' ' + 'name'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    errorText: _lastNameError,
                    errorMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'email'.tr(),
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  readOnly: !_isEditable,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    hintText: 'enter'.tr() + ' ' + 'email'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    errorText: _emailError,
                    errorMaxLines: 2,
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),

                Text(
                  'dob'.tr(),
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                CustomDOBDropdown(
                  onChanged: (value) {
                    setState(() {
                      _dobController.text = value;
                    });
                  },
                ),
                const SizedBox(height: 20),

                Text(
                  'password'.tr(),
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  readOnly: !_isEditable,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    hintText: 'enter'.tr() + ' ' + 'password'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    errorText: _passwordError,
                    errorMaxLines: 3,
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'confirm'.tr() + ' ' + 'password'.tr(),
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  readOnly: !_isEditable,
                  obscureText: !_isConfirmPasswordVisible,
                  onChanged: (value) {
                    setState(() {
                      if (_passwordController.text != value) {
                        _confirmPasswordError = 'Passwords do not match';
                      } else {
                        _confirmPasswordError = null;
                      }
                    });
                  },
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    hintText: 'confirm'.tr() +
                        ' ' +
                        'your'.tr() +
                        ' ' +
                        'password'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    errorText: _confirmPasswordError,
                    errorMaxLines: 2,
                  ),
                ),
                SizedBox(height: 24),

                GradientButton(
                  text: 'save'.tr(),
                  onPressed: () {
                    _updateProfile();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _updateProfile() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final phoneNumber = widget.phoneNumber;
    final dob = _dobController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password != confirmPassword) {
      // show error (passwords don't match)
      return;
    }

    final userData = {
      'mobile_number': phoneNumber,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'dob': dob,
      'password': password,
    };

    bool success = await UserService().updateUser(userData, _imageFile);

    if (success) {
      await _storage.write(key: 'isRegistered', value: 'true');

      setState(() {
        _isEditable = false;
      });

      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        title: 'Success',
        desc: 'Your profile has been set up successfully!',
        btnOkOnPress: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DashboardPage(initialIndex: 3),
            ),
          );
        },
      ).show();
    } else {
      // show error message
    }
  }
}
