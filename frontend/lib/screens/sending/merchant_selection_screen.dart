import 'package:flutter/material.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/progress_bar.dart';
import 'package:frontend/screens/dashboard/merchants_screen.dart';
import 'package:frontend/routes/routes.dart';

class MerchantSelectionScreen extends StatefulWidget {
  final int giftcardId;

  const MerchantSelectionScreen({Key? key, required this.giftcardId}) : super(key: key);

  @override
  State<MerchantSelectionScreen> createState() => _MerchantSelectionScreenState();
}

class _MerchantSelectionScreenState extends State<MerchantSelectionScreen> {
  String searchQuery = '';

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
            const StepProgressBar(currentStep: 1, type: 'full'),
            const SizedBox(height: 20),

            // Merchant Widget
            Expanded(
              child: MerchantsScreen(
                onMerchantSelected: (merchant) async {
                  final merchantId = merchant['id'];

                  await GiftcardService().updateGiftcardField(
                    giftcardId: widget.giftcardId,
                    field: 'merchant_id',
                    value: merchantId,
                  );

                  Navigator.pushNamed(
                    context,
                    AppRoutes.giftCardSelection,
                    arguments: {
                      'giftcardId': widget.giftcardId,
                      'merchantId': merchantId,
                      'type': "full" 
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
