import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:frontend/theme/app_gradients.dart';

class GiftcardQRScreen extends StatelessWidget {
  final String giftcard_qr;

  const GiftcardQRScreen({super.key, required this.giftcard_qr});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('redeem_card'.tr(), style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Center(
          child: QrImageView(
            data: giftcard_qr, 
            version: QrVersions.auto,
            size: MediaQuery.of(context).size.width * 0.7,
            backgroundColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
