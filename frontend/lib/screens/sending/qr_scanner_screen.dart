import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({Key? key}) : super(key: key);

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool hasScanned = false;
  final MobileScannerController controller = MobileScannerController();

  void _handleDetection(BarcodeCapture capture) async {
    if (hasScanned) return;

    final barcode = capture.barcodes.first;
    final value = barcode.rawValue;
    
    if (value != null && value.isNotEmpty) {
      setState(() => hasScanned = true);
      controller.stop();

      String number = value.replaceAll(RegExp(r'^USER:\s*'), '').trim();

      await Navigator.pushNamed(
        context,
        AppRoutes.receiverDetails,
        arguments: {
          'number': number,
          'name': null, 
        },
      );

      setState(() => hasScanned = false);
      controller.start();
    } else {
      Fluttertoast.showToast(msg: 'Invalid QR Code');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: BackButton(color: Colors.white),
        foregroundColor: Colors.white,
        title: const Text("Scan QR Code")),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center, 
          children: [
            const Spacer(),
            Center(
              child: SizedBox(
                width: 300, 
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: MobileScanner(
                    controller: controller,
                    onDetect: (capture) {
                      _handleDetection(capture);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Place the QR code inside the box',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
