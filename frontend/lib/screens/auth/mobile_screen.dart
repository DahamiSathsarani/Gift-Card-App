import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/widgets/phone_field.dart';
import 'package:frontend/enums/otp_verify_type.dart';

class MobileNumberPage extends StatefulWidget {
  final OTPVerifyPageType pageType;
  const MobileNumberPage({Key? key, required this.pageType}) : super(key: key);

  @override
  _MobileNumberPageState createState() => _MobileNumberPageState();
}

class _MobileNumberPageState extends State<MobileNumberPage> {
  String _completePhoneNumber = '';
  final TextEditingController _phoneController = TextEditingController();

  String _getButtonText() {
    switch (widget.pageType) {
      case OTPVerifyPageType.createAccount:
        return 'create_acc'.tr();
      case OTPVerifyPageType.forgotPassword:
        return 'send_otp'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                        'assets/logo white.png',
                        width: 80,
                        height: 80,
                    ),
                    
                    Text(
                        'hello'.tr(),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                        'otp_message'.tr(),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 50),

                    Center(
                      child: Column(
                        children: [
                            AppCustomPhoneInputField(
                              hintText: 'Phone number',
                              controller: _phoneController,
                              onChanged: (value) {
                                _completePhoneNumber = value.completeNumber;
                              },
                            ),
                            const SizedBox(height: 30),
                    
                            GradientButton(
                              text: _getButtonText(),
                              onPressed: () {
                               _showPhoneNumberConfirmationDialog(context, _completePhoneNumber); 
                              }
                            )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showPhoneNumberConfirmationDialog(BuildContext context, String phoneNumber) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Align(
          alignment: Alignment.topCenter, 
          child: Dialog(
            insetPadding: const EdgeInsets.only(top: 50, left: 16, right: 16),
            backgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppGradients.secondaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.blueColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'confirm_phone'.tr(),
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$phoneNumber',
                      style: const TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Column(
                      children: [
                        GradientButton(
                          text: 'confirm'.tr(),
                          onPressed: () {
                            Navigator.pop(context);
                            _sendOTP(phoneNumber);
                          },
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.grayColor,
                            ),
                            child: Text(
                              'cancel'.tr(),
                              style: TextStyle(color: Colors.white, fontSize: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _sendOTP(String phoneNumber) async {
    print("Processing OTP for: $phoneNumber");

    if (widget.pageType == OTPVerifyPageType.createAccount) {
      bool isOtpSent = await UserService().registerUser(phoneNumber);

      if (isOtpSent) {
        Navigator.pushNamed(
          context,
          AppRoutes.otpVerify,
          arguments: {
            'phoneNumber': phoneNumber,
            'type': OTPVerifyPageType.createAccount,
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to send OTP")),
        );
      }

    } else if (widget.pageType == OTPVerifyPageType.forgotPassword) {
      try {
        final response = await UserService().getUserDetails(phoneNumber);

        if (response.statusCode == 200) {
          bool isOtpSent = await UserService().generateOtp(phoneNumber);

          if (isOtpSent) {
            Navigator.pushNamed(
              context,
              AppRoutes.otpVerify,
              arguments: {
                'phoneNumber': phoneNumber,
                'type': OTPVerifyPageType.forgotPassword,
              },
            );
          } else {
            Fluttertoast.showToast(
              msg: "Failed to send OTP",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.TOP,
              backgroundColor: Colors.red,
              textColor: Colors.white,
              fontSize: 16.0,
            );
          }

        } else if (response.statusCode == 404) {
          Fluttertoast.showToast(
            msg: "No user found",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Something went wrong")),
          );
        }

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Network error. Please try again.")),
        );
      }
    }
  }

}
