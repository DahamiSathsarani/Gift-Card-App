import 'package:flutter/material.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/theme/app_font.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:easy_localization/easy_localization.dart';

class AppCustomPhoneInputField extends StatefulWidget {
  final String initialCountryCode;
  final Function(dynamic)? onChanged;
  final double height;
  final String? hintText;
  final TextEditingController? controller;

  const AppCustomPhoneInputField({
    super.key,
    this.initialCountryCode = 'LK',
    this.onChanged,
    this.height = 50.0,
    this.controller,
    this.hintText,
  });

  @override
  State<AppCustomPhoneInputField> createState() => _AppCustomPhoneInputFieldState();
}

class _AppCustomPhoneInputFieldState extends State<AppCustomPhoneInputField> {
  final _formKey = GlobalKey<FormState>();
  bool _isValid = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: IntlPhoneField(
        controller: widget.controller,
        initialCountryCode: widget.initialCountryCode,
        cursorColor: AppColors.purpleColor,
        style: TextStyle(
          color: AppColors.blackColor,
          fontFamily: AppFont.lexendFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        dropdownTextStyle: TextStyle(
          color: AppColors.blackColor,
          fontFamily: AppFont.lexendFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText?.tr() ?? 'Enter your phone number',
          hintStyle: TextStyle(
            color: AppColors.blackColor.withOpacity(0.6),
            fontFamily: AppFont.lexendFontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 12.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.blueColor),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red, width: 1.5),
          ),
          counterText: '',
        ),
        validator: (value) {
          if (value == null || value.number.isEmpty) {
            return 'Phone number is required';
          }

          final digitsOnly = RegExp(r'^\d+$');

          if (!digitsOnly.hasMatch(value.number)) {
            return 'Phone number must contain digits only';
          }

          return null;
        },
        onChanged: (phone) {
          final valid = _formKey.currentState?.validate() ?? false;
          setState(() {
            _isValid = valid;
          });
          widget.onChanged?.call(phone);
        },
      ),
    );
  }

  bool isValid() => _isValid;
}
