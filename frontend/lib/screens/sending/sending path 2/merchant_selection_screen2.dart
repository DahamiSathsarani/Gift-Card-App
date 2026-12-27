import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/progress_bar.dart';
import 'package:frontend/screens/dashboard/merchants_screen.dart';
import 'package:frontend/routes/routes.dart';

class MerchantSelectionScreen2 extends StatefulWidget {
  const MerchantSelectionScreen2({Key? key}) : super(key: key);

  @override
  State<MerchantSelectionScreen2> createState() => _MerchantSelectionScreen2State();
}

class _MerchantSelectionScreen2State extends State<MerchantSelectionScreen2> {
  String searchQuery = '';
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  String? senderMobileNumber;

  @override
  void initState() {
    super.initState();
    fetchSenderMobileNumber();
  }

  Future<void> fetchSenderMobileNumber() async {
    String? mobile = await secureStorage.read(key: 'phone');
    setState(() {
      senderMobileNumber = mobile;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: const Text('Select Merchant', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.primaryGradient),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const StepProgressBar(currentStep: 0, type: 'short'),
            const SizedBox(height: 20),

            Expanded(
              child: MerchantsScreen(
                onMerchantSelected: (merchant) async {
                  final merchantId = merchant['id'];

                  final data = await GiftcardService().createGiftcard(senderMobileNumber!, "merchant_id", merchantId);

                  if (data != null) {
                    int giftcardId = data['id'];
                    Navigator.pushNamed(
                      context,
                      AppRoutes.giftCardSelection,
                      arguments: {
                      'giftcardId': giftcardId,
                      'merchantId': merchantId,
                      'type': "short" 
                    },
                    );
                  } else {
                    Fluttertoast.showToast(msg: 'Failed to create giftcard');
                  }
                  
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
