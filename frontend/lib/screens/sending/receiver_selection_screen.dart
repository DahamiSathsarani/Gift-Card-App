import 'package:flutter/material.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/contact_list.dart';
import '../../widgets/progress_bar.dart';

class ReceiverSelectionScreen extends StatelessWidget {
  const ReceiverSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: BackButton(color: Colors.white),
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
              const SizedBox(height: 20),
              const StepProgressBar(currentStep: 0, type: 'full'),
              const SizedBox(height: 60),
              const Text(
                "Select Your Yaloo",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
        
              ElevatedButton.icon(
                onPressed: () {
                 Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactListScreen(
                      onContactTap: (contact) {
                        final selectedNumber = contact.phones.first.normalizedNumber;
                        final displayName = contact.displayName;

                        Navigator.pushNamed(
                          context,
                          AppRoutes.receiverDetails,
                          arguments: {
                            'number': selectedNumber,
                            'name': displayName,
                          },
                        );
                      },
                    ),
                  ),
                );
                },
                icon: const Icon(Icons.phone, color: Colors.green, size: 20,),
                label: const Text("Select from contacts", style: TextStyle(fontSize: 16),),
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
                icon: const Icon(Icons.qr_code, color: Colors.pink, size: 20,),
                label: const Text("Scan Receiver QR Code", style: TextStyle(fontSize: 16),),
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
