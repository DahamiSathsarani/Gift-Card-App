import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/contact_list.dart';
import 'package:frontend/widgets/feedback_dialog.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:frontend/routes/routes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:frontend/widgets/report_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _storage = const FlutterSecureStorage();
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPhoneNumber();
  }

  Future<void> _loadPhoneNumber() async {
    final storedPhone = await _storage.read(key: 'phone');
    if (storedPhone != null) {
      final response = await UserService().getUserDetails(storedPhone);
      final data = jsonDecode(response.body);
      print("user d: $data");

      setState(() {
        userData = data;
        isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await _storage.delete(key: 'access_token'); 

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height),
            child: IntrinsicHeight(
              child: Column(
                  children: [
                    isLoading
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 50),
                            child: CircularProgressIndicator(color: Colors.white),
                          )
                        : Column(
                          children: [
                            (userData?['isRegistered'] == 1)
                                ? _buildRegisteredProfile(userData!)
                                : _buildUnregisteredProfile(),
                            const SizedBox(height: 30),
              
                            buildSectionTitle('general'.tr()),
                            buildMenuItem(Icons.contacts, 'contacts'.tr(), onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ContactListScreen(
                                    onContactTap: (_) {},
                                  ),
                                ),
                              );
                            }),
                            buildMenuItem(Icons.notifications, 'notifications'.tr()),
              
                            if (userData?['isRegistered'] == 1) ...[
                              buildSectionTitle('feedback'.tr().toUpperCase()),
                              buildMenuItem(Icons.report, 'report'.tr(),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => const ReportDialog(),
                                  );
                                },
                              ),
                              buildMenuItem(Icons.send, '${'send'.tr()} ${'feedback'.tr()}',
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => const FeedbackDialog(),
                                  );
                                },
                              ),
                              buildSectionTitle('acc'.tr().toUpperCase()),
                              buildMenuItem(Icons.lock, 'pw_security'.tr(), onTap: () {
                                Navigator.pushNamed(context, AppRoutes.passwordSecurity);
                              }),
                              buildMenuItem(Icons.logout, 'logout'.tr(), onTap: _logout),
                              buildMenuItem(Icons.delete, '${'delete'.tr()} ${'acc'.tr()}', onTap: () {
                                _showDeleteConfirmationDialog();
                              }),
                            ],
                          ],
                        ),
                  ],
                ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisteredProfile(Map<String, dynamic> user) {
    String fullName = user['first_name'] + ' ' + user['last_name'];

    return Column(
      children: [
        const SizedBox(height: 10),
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.myQrCode,
                  arguments: {
                    'profile_qr': userData?['profile_qr'],
                    'fullName': fullName,
                  },
                );
              },
              child: Image.asset(
                'assets/default_qr.png',
                height: 300,
              ),
            ),
            Positioned(
              bottom: -40,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 37,
                  backgroundImage: (user['profile_picture'] != null &&
                          user['profile_picture'].toString().isNotEmpty)
                      ? NetworkImage(user['profile_picture'])
                      : const AssetImage('assets/default_avatar.png') as ImageProvider,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 45),
        Text(
          fullName,
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          user['mobile_number'] ?? '',
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildUnregisteredProfile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundImage: AssetImage('assets/default_avatar.png'),
              backgroundColor: Colors.transparent,
            ),
            const SizedBox(height: 20),
            Text(
              'Welcome!',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'complete_your_profile_to_get_started'.tr(), 
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                text: 'complete_profile'.tr(),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.profileSetup,
                    arguments: userData?['mobile_number'],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1D1B2E),
          borderRadius: BorderRadius.circular(15),
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.white),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
          onTap: onTap,
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppGradients.secondaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              margin: const EdgeInsets.all(3),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.blueColor, 
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    '${'confirm_acc_delete'.tr()}?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${'are_you_sure_delete'.tr()}?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('cancel'.tr(), style: const TextStyle(color: Colors.white)),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(
                            context,
                            AppRoutes.deleteReason,
                            arguments: userData?['mobile_number'],
                          );
                        },
                        child: Text(
                          'confirm'.tr(),
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

}
