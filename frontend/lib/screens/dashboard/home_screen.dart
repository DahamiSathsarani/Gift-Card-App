import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/widgets/profile_giftcard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late PageController? _pageController;
  late Timer _timer;
  List<dynamic> receivedCards = [];
  bool isLoading = true;
  final now = DateTime.now();

  final List<String> imagePaths = [
    'assets/banner1.jpg',
    'assets/banner2.jpg',
    'assets/banner3.jpg',
    'assets/banner4.jpg',
  ];

  Future<void> _loadReceivedCards() async {
    String? senderMobile = await _secureStorage.read(key: 'phone');

    if (senderMobile == null || senderMobile.isEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }
    
    final data = await GiftcardService().getReceivedGiftcards(senderMobile);

    setState(() {
      receivedCards = data ?? [];
      isLoading = false;
    });
  }

  String formatDate(String? rawDate, {String pattern = 'yyyy.MM.dd'}) {
    if (rawDate == null) return '';
    try {
      final parsedDate = DateTime.parse(rawDate);
      return DateFormat(pattern).format(parsedDate);
    } catch (_) {
      return rawDate; 
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.98);

    _loadReceivedCards();

    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_pageController!.hasClients) {
        int nextPage = _pageController!.page!.round() + 1;
        if (nextPage >= imagePaths.length) {
          nextPage = 0;
        }
        _pageController?.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newCards = receivedCards.where((card) {
      final expireDate = DateTime.tryParse(card['expire_date'] ?? '');
      return card['is_redeemed'] == 0 && expireDate != null && expireDate.isAfter(now);
    }).toList();

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: AppGradients.primaryGradient,
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: SizedBox(
                      height: 220,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: imagePaths.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                imagePaths[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppGradients.secondaryGradient,
                          borderRadius: BorderRadius.circular(38),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.blueColor,
                            borderRadius: BorderRadius.circular(35),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.sendingSelection,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(35),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/send.png', 
                                  width: 30,
                                  height: 30,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'send_card'.tr(),
                                  style: TextStyle(fontSize: 12, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(38),
                          gradient: AppGradients.secondaryGradient,
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DashboardPage(initialIndex: 1),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(35),
                            ),
                          ),
                          child:Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/receive.png', 
                                width: 30,
                                height: 30,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'receive_card'.tr(),
                                style: TextStyle(fontSize: 12, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'received'.tr(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: AppColors.grayColor,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        child: isLoading
                            ? Center(child: CircularProgressIndicator())
                            : newCards.isEmpty
                                ? Center(
                                    child: Text(
                                      'No new gift cards received',
                                      style: TextStyle(color: Colors.white70, fontSize: 16),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: newCards.length,
                                    itemBuilder: (context, index) {
                                      final card = newCards[index];
                                      return ProfileGiftCard(card: card, isSentCard: false, isNew: true, onView: () {}, onClaim: () {});
                                    },
                                  ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

}
