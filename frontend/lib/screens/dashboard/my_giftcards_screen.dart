import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/profile_giftcard.dart';
import 'package:intl/intl.dart';

class MyGiftCardsScreen extends StatefulWidget {
  MyGiftCardsScreen({super.key});

  @override
  _MyGiftCardsScreenState createState() => _MyGiftCardsScreenState();
}

class _MyGiftCardsScreenState extends State<MyGiftCardsScreen> with SingleTickerProviderStateMixin {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late TabController _tabController;
  List<dynamic> purchasedCards = [];
  List<dynamic> receivedCards = [];
  bool isLoading = true;
  final now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchGiftCards();
  }

  Future<void> _fetchGiftCards() async {
    String? senderMobile = await _secureStorage.read(key: 'phone');
    
    if (senderMobile == null || senderMobile.isEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    setState(() => isLoading = true);

    final purchased = await GiftcardService().getGiftcards(senderMobile);
    final received = await GiftcardService().getReceivedGiftcards(senderMobile);

    setState(() {
      purchasedCards = purchased ?? [];
      receivedCards = received ?? [];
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
  Widget build(BuildContext context) {
    final isPurchaseTab = _tabController.index == 0;

    final readyToSend = purchasedCards.where((c) => c['status'] == 'PURCHASED').toList();
    final sentCards = purchasedCards.where((c) => c['status'] == 'SENT').toList();

    final newCards = receivedCards.where((card) {
      final expireDate = DateTime.tryParse(card['expire_date'] ?? '');
      return card['is_redeemed'] == 0 && expireDate != null && expireDate.isAfter(now);
    }).toList();

    final expiredOrUsedCards = receivedCards.where((card) {
      final expireDate = DateTime.tryParse(card['expire_date'] ?? '');
      return card['is_redeemed'] == 1 || (expireDate != null && expireDate.isBefore(now));
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.transparent,
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(10),
              ),
              labelColor: AppColors.pinkColor,
              labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              unselectedLabelColor: Colors.white70,
              onTap: (_) => setState(() {}),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: [
                Tab(text: "purchased".tr()),
                Tab(text: "received".tr()),
              ],
            ),
          ),
          const SizedBox(height: 10),
      
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : isPurchaseTab
                      ? _buildPurchasedTab(readyToSend, sentCards)
                      : _buildReceivedTab(newCards, expiredOrUsedCards),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchasedTab(List<dynamic> readyToSend, List<dynamic> sentCards) {
    return ListView(
      children: [
        if (readyToSend.isNotEmpty) ...[
          _buildSectionTitle("ready_to_send".tr()),
          ...readyToSend.map((card) => _buildReadyToSendCard(card as Map<String, dynamic>)),
        ],
        if (sentCards.isNotEmpty) ...[
          _buildSectionTitle("sent_cards".tr()),
          ...sentCards.map((card) => ProfileGiftCard(card: card as Map<String, dynamic>, isSentCard: true, isNew: false, onView: () {}, onClaim: () {},)),
        ],
        if (readyToSend.isEmpty && sentCards.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text("no_purchased_cards".tr(), style: TextStyle(color: Colors.white)),
            ),
          ),
      ],
    );
  }

  Widget _buildReceivedTab(List<dynamic> newCards, List<dynamic> expiredOrUsedCards) {
    return ListView(
      children: [
        if (newCards.isNotEmpty) ...[
          _buildSectionTitle("new".tr()),
          ...newCards.map((card) => ProfileGiftCard(card: card as Map<String, dynamic>, isSentCard: false, isNew: true, onView: () {}, 
                    onClaim: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.giftcardQrCode,
                        arguments: card['qr_code'],
                      );
                    },)),
        ],
        if (expiredOrUsedCards.isNotEmpty) ...[
          _buildSectionTitle("expired_used_cards".tr()),
          ...expiredOrUsedCards.map((card) => ProfileGiftCard(card: card as Map<String, dynamic>, isSentCard: false, isNew: false, onView: () {}, onClaim: () {},)),
        ],
        if (newCards.isEmpty && expiredOrUsedCards.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text("no_received_cards".tr(), style: TextStyle(color: Colors.white)),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildReadyToSendCard(Map<String, dynamic> card) {
    final receiver = card['receiver'];
    final receiverMobile = card['receiver_mobile'];
    final receiverName = receiver != null
        ? "${receiver['first_name'] ?? ''} ${receiver['last_name'] ?? ''}".trim()
        : (receiverMobile ?? 'Select Yaloo');
    final showSelectYaloo = card['receiver_mobile'] == null;

    return Card(
      color: AppColors.blueColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  receiverName,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    if (showSelectYaloo) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.selectReceiver2, 
                        arguments: card['id'],
                      );
                    } else {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.confirmGiftcard,
                        arguments: card['id'],
                      );
                    }
                  },
                  child: Container(
                    width: 100,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppGradients.buttonGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      showSelectYaloo ? 'select_yaloo'.tr() : 'share_now'.tr(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "${card['merchant']?['name']} Rs.${card['amount']}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.yellowColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(formatDate(card['purchased_date']), style: const TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }

}
