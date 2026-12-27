import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/contact_list.dart';

class ReceiverSelectionScreen2 extends StatefulWidget {
  final int giftcardId;

  const ReceiverSelectionScreen2({super.key, required this.giftcardId});

  @override
  State<ReceiverSelectionScreen2> createState() => _ReceiverSelectionScreen2State();
}

class _ReceiverSelectionScreen2State extends State<ReceiverSelectionScreen2> {
  String? selectedPhoneNumber;

  Future<void> _openContactListAndPickContact() async {
    final selectedContact = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContactListScreen(
          onContactTap: (contact) {
            Navigator.pop(context, contact);
          },
        ),
      ),
    );

    if (selectedContact != null) {
      final phone = selectedContact.phones.first.normalizedNumber;
      setState(() {
        selectedPhoneNumber = phone;
      });

      final success = await GiftcardService().updateGiftcardField(
       giftcardId: widget.giftcardId,
        field: 'receiver_mobile',
        value: selectedPhoneNumber,
      );

      if (success) {
        Navigator.pushNamed(
            context,
            AppRoutes.confirmGiftcard,
            arguments: widget.giftcardId,
        );
      } else {
        Fluttertoast.showToast(msg: 'Failed to update phone number.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: const Text("Select Receiver", style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              const SizedBox(height: 60),
              const Text(
                "Select Your Yaloo",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _openContactListAndPickContact,
                icon: const Icon(Icons.phone, color: Colors.green, size: 20),
                label: const Text("Select from contacts", style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.qrScanner,
                  );
                },
                icon: const Icon(Icons.qr_code, color: Colors.pink, size: 20),
                label: const Text("Scan Receiver QR Code", style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
