import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/enums/otp_verify_type.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/theme/app_gradients.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final List<Map<String, String>> _languages = [
    {'label': 'සිංහල', 'code': 'si'},
    {'label': 'தமிழ்', 'code': 'ta'},
    {'label': 'English', 'code': 'en'},
  ];

  int _selectedIndex = 1;

  final FixedExtentScrollController _scrollController =
      FixedExtentScrollController(initialItem: 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              SizedBox(
                height: 200,
                child: ListWheelScrollView.useDelegate(
                  controller: _scrollController,
                  physics: const FixedExtentScrollPhysics(),
                  itemExtent: 50,
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: (context, index) {
                      final isSelected = index == _selectedIndex;
                      final lang = _languages[index];

                      return GestureDetector(
                        onTap: () async {
                          final selectedLangCode = _languages[index]['code']!;
                          final storage = FlutterSecureStorage();

                          await storage.write(key: 'langCode', value: selectedLangCode);
                          await context.setLocale(Locale(selectedLangCode));

                          final phone = await storage.read(key: 'phone');
                          final isRegistered = await storage.read(key: 'isRegistered');

                          if (phone == null) {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.mobileVerify,
                              arguments: OTPVerifyPageType.createAccount,
                            );
                          } else if (isRegistered != 'true') {
                            Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
                          } else {
                            Navigator.pushReplacementNamed(context, AppRoutes.login);
                          }
                        },
                        behavior: HitTestBehavior.translucent,
                        child: Center(
                          child: Text(
                            lang['label']!,
                            style: TextStyle(
                              fontSize: isSelected ? 30 : 20,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: _languages.length,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Select your language',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Choose a language to continue',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
