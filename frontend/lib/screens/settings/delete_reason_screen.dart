import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:fluttertoast/fluttertoast.dart';

class DeleteReasonScreen extends StatefulWidget {
  final String mobileNumber;

  const DeleteReasonScreen({super.key, required this.mobileNumber});

  @override
  State<DeleteReasonScreen> createState() => _DeleteReasonScreenState();
}

class _DeleteReasonScreenState extends State<DeleteReasonScreen> {
  String? selectedReason;

  final List<String> reasons = [
    'Not useful',
    'Privacy concerns',
    'Switching to another app',
    'Too many notifications',
    'Technical issues or bugs',
    'Takes too much storage',
    'Prefer not to say',
    'Other',
  ];

  void _confirmDelete() async {
    if (selectedReason != null) {
      final response = await UserService().deleteAccount(widget.mobileNumber, selectedReason!);
      Fluttertoast.showToast(msg: response.toString());
      if (response.statusCode == 200) {
        final storage = FlutterSecureStorage();
        await storage.deleteAll();

        Fluttertoast.showToast(
          msg: "Account deleted successfully!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );

        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.splash, (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete account')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Reason'),
        backgroundColor: Colors.black,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: ListView(
          padding: const EdgeInsets.all(25),
          children: [
            Text(
              'select_reason'.tr(),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            ...reasons.map((reason) => RadioListTile<String>(
                  title: Text(reason, style: const TextStyle(color: Colors.white)),
                  value: reason,
                  groupValue: selectedReason,
                  activeColor: Colors.white,
                  onChanged: (value) => setState(() => selectedReason = value),
                )),
            const SizedBox(height: 20),
            
            Container(
              decoration: BoxDecoration(
                gradient: AppGradients.secondaryGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.blueColor, 
                  borderRadius: BorderRadius.circular(26),
                ),
                child: TextButton(
                  onPressed: _confirmDelete,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  ),
                  child: Text(
                    'delete_acc'.tr(),
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
