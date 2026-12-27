import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:frontend/widgets/gradient_text.dart';
import 'package:frontend/widgets/progress_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ReceiverDetailsScreen extends StatefulWidget {
  final String mobileNumber;
  final String? displayName;

  const ReceiverDetailsScreen({Key? key, required this.mobileNumber, this.displayName,})
      : super(key: key);

  @override
  State<ReceiverDetailsScreen> createState() => _ReceiverDetailsScreenState();
}

class _ReceiverDetailsScreenState extends State<ReceiverDetailsScreen> {
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  Map<String, dynamic>? user;
  bool isLoading = true;
  String? senderMobileNumber;

  @override
  void initState() {
    super.initState();
    fetchSenderMobileNumber();
    fetchUserData();
  }

  Future<void> fetchSenderMobileNumber() async {
    String? mobile = await secureStorage.read(key: 'phone');
    setState(() {
      senderMobileNumber = mobile;
    });
  }

  Future<void> fetchUserData() async {
    try {
      final response = await UserService().getUserDetails(widget.mobileNumber);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data is Map<String, dynamic>) {
          setState(() {
            user = data;
            isLoading = false;
          });
        } else {
          showError();
        }
      } else {
        showError();
      }
    } catch (e) {
      showError();
    }
  }

  void showError() {
    Fluttertoast.showToast(
      msg: "Unregistered User",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
      fontSize: 16.0,
    );
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: const Text('Receiver', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.primaryGradient),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 20),
              const StepProgressBar(currentStep: 0, type: 'full'),
              SizedBox(height: 50),
              Text(
                'validate_receiver'.tr(),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              if (isLoading)
                const Expanded(
                    child: Center(child: CircularProgressIndicator()))
              else
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 50),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 70,
                                backgroundImage: NetworkImage(
                                  user != null
                                      ? (user!['profile_picture'] ?? 'https://cdn-icons-png.flaticon.com/512/149/149071.png')
                                      : 'https://cdn-icons-png.flaticon.com/512/149/149071.png',
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                user != null
                                    ? '${user!['first_name'] ?? ''} ${user!['last_name'] ?? ''}'
                                    : widget.displayName ?? 'Unknown Contact',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              if (user != null && user!['email'] != null)
                                Text(
                                  user!['email'],
                                  style:
                                      const TextStyle(color: Colors.white70, fontSize: 18),
                                  textAlign: TextAlign.center,
                                ),
                              const SizedBox(height: 4),
                              Text(
                                widget.mobileNumber,
                                style: const TextStyle(color: Colors.grey, fontSize: 17),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context, AppRoutes.selectReceiver);
                              },
                              child: GradientText(
                                text: 'change_receiver'.tr(),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                                gradient: AppGradients.secondaryGradient,
                              ),
                            ),
                            const SizedBox(height: 20),
                            GradientButton(
                              text: 'accept_proceed'.tr(),
                              onPressed: () async {
                                if (senderMobileNumber == null) {
                                  Fluttertoast.showToast(
                                      msg: 'Sender mobile number not available');
                                  return;
                                }

                                final data = await GiftcardService().createGiftcard(
                                    senderMobileNumber!, "receiver_mobile", widget.mobileNumber);

                                if (data != null) {
                                  int giftcardId = data['id'];
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.selectMerchant,
                                    arguments: giftcardId,
                                  );
                                } else {
                                  Fluttertoast.showToast(msg: 'Failed to create giftcard');
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
