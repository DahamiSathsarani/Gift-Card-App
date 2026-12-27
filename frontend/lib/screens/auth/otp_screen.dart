import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/enums/otp_verify_type.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/theme/app_theme.dart';

class OTPInputPage extends StatefulWidget {
  final String phoneNumber;
  final OTPVerifyPageType pageType;

  OTPInputPage({required this.phoneNumber, required this.pageType});

  @override
  State<OTPInputPage> createState() => _OTPInputPageState();
}

class _OTPInputPageState extends State<OTPInputPage> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final List<TextEditingController> _controllers =
      List.generate(5, (_) => TextEditingController());

  Timer? _timer;
  int _remainingSeconds = 60; 

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = 60; 
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingSeconds == 0) {
        timer.cancel();
        setState(() {}); 
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  String get _timerText {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  void _resendOtp() async {
    bool isOtpSent = await UserService().registerUser(widget.phoneNumber);

    if (isOtpSent) {
      Fluttertoast.showToast(
        msg: "OTP resent successfully!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.blue,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      _startTimer(); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to send OTP")),
      );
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
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/logo white.png', width: 80, height: 80),
                SizedBox(height: 10),
                Text('Enter 5-digit code',
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text('Enter the code sent to ${widget.phoneNumber}',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
                SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(5, (index) {
                    return SizedBox(
                      width: 60,
                      child: TextFormField(
                        controller: _controllers[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 24),
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: InputDecoration(
                          counterText: "",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty && index < 4) {
                            FocusScope.of(context).nextFocus();
                          } else if (value.isEmpty && index > 0) {
                            FocusScope.of(context).previousFocus();
                          }

                          if (_controllers.every((c) => c.text.isNotEmpty)) {
                            _checkOtpAndVerify();
                          }
                        },
                      ),
                    );
                  }),
                ),
                SizedBox(height: 28),

                Column(
                  children: [
                    Text(
                      "Didn’t receive the OTP? ",
                      style: TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                    SizedBox(height: 10),
                    GestureDetector(
                        onTap: _remainingSeconds == 0 ? _resendOtp : null,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: _remainingSeconds == 0
                                ? AppGradients.secondaryGradient
                                : LinearGradient(
                                    colors: [
                                      AppColors.yellowColor.withOpacity(0.4),
                                      AppColors.orangeColor.withOpacity(0.4),
                                      AppColors.pinkColor.withOpacity(0.4),
                                      AppColors.purpleColor.withOpacity(0.4),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _remainingSeconds == 0
                                ? "Resend OTP"
                                : "Resend OTP $_timerText",
                            style: TextStyle(
                              color: _remainingSeconds == 0 ? Colors.white : Colors.white70,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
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
  }

  void _checkOtpAndVerify() async {
    final otp = _controllers.map((e) => e.text).join();

    if (otp.length == 5) {
      final response = await UserService().verifyOtp(widget.phoneNumber, otp);
      final data = jsonDecode(response.body);

      if (data['statusCode'] == 200) {
        
        if (data['user']['isRegistered'] == 0) {
          await _storage.write(key: 'isRegistered', value: 'false');
        } else {
          await _storage.write(key: 'isRegistered', value: 'true');
        }

        await _storage.write(key: 'phone', value: widget.phoneNumber);

        Fluttertoast.showToast(
          msg: "OTP verified successfully!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );

        if (widget.pageType == OTPVerifyPageType.createAccount) {
          Navigator.pushReplacementNamed(
            context,
            '/dashboard',
            arguments: widget.phoneNumber,
          );
        } else if (widget.pageType == OTPVerifyPageType.forgotPassword) {
          Navigator.pushReplacementNamed(
            context,
            '/resetPassword',  
            arguments: widget.phoneNumber,
          );
        }

      } else if (data['message'] == 'Invalid OTP') {
        Fluttertoast.showToast(
          msg: 'Invalid OTP',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      } else if (data['message'] == 'OTP expired') {
        Fluttertoast.showToast(
          msg: 'OTP expired',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    }
  }
}
