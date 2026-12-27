import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:share_plus/share_plus.dart';

class CardConfirmationScreen extends StatefulWidget {
  final int giftcardId;

  const CardConfirmationScreen({super.key, required this.giftcardId});

  @override
  State<CardConfirmationScreen> createState() => _CardConfirmationScreenState();
}


class _CardConfirmationScreenState extends State<CardConfirmationScreen> {
  Map<String, dynamic>? card;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchGiftcard();
  }

  Future<void> _fetchGiftcard() async {
    try {
      final fetchedCard = await GiftcardService().getGiftcardById(widget.giftcardId);
      setState(() {
        card = fetchedCard;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
     if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Card Confirmation')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text('Card Confirmation')),
        body: Center(child: Text(errorMessage!)),
      );
    }

    final receiver = card!['receiver'];
    final receiverMobile = card!['receiver_mobile'];
    final merchant = card!['merchant'] as Map<String, dynamic>? ?? {};
    final categoryDesign = card!['category_design'] as Map<String, dynamic>? ?? {};
    final designImage = categoryDesign['design'] ?? '';
    
    return Scaffold(
      backgroundColor: Color(0xFF0B0620),
      appBar: AppBar(
        backgroundColor: Color(0xFF0B0620),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(designImage),
                  ),
                  const SizedBox(height: 40),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Review Your Card",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _gradientButton(
                        text: "View QR",
                        fontSize: 14,
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                 _sectionTitle("To"),
                  receiver != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow(
                              "Name",
                              "${receiver['first_name'] ?? ''} ${receiver['last_name'] ?? ''}".trim(),
                            ),
                            _infoRow("Email", receiver['email'] ?? ''),
                            _infoRow("Phone Number", receiver['mobile_number'] ?? ''),
                          ],
                        )
                      : _infoRow("Phone Number", receiverMobile ?? ''),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _gradientButton(
                        text: "Edit",
                        fontSize: 14,
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  _sectionTitle("Merchant"),
                  _infoRow("Name", merchant['name']),
                  const SizedBox(height: 20),

                  _infoRow("Total", "${card!['amount']} LKR"),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: (receiver != null)
              ? GradientButton(
                  text: 'send_card'.tr(),
                  onPressed: () => _handleSend(context),
                )
              : GradientButton(
                  text: 'share_now'.tr(),
                  onPressed: () => _handleShare(context),
                ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        title,
        style: TextStyle(
          color: Color(0xFFF763B9),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradientButton({
    required String text,
    required double fontSize,
    required EdgeInsets padding,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.buttonGradient,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: padding,
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSend(BuildContext context) async {
    try {
      await GiftcardService().updateGiftcardField(
        giftcardId: card!['id'],
        field: 'status',
        value: "SENT",
      );

      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        title: 'Success',
        desc: 'Gift card has been sent successfully!',
        btnOkOnPress: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DashboardPage(initialIndex: 1),
            ),
          );
        },
      ).show();
    } catch (e) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.topSlide,
        title: 'Error',
        desc: 'Failed to send the gift card. Please try again.',
        btnOkOnPress: () {},
      ).show();
    }
  }

  
  void _handleShare(BuildContext context) {
    final qrCodeUrl = card!['qr_code'] ?? 'https://yourdomain.com/giftcard/qr/${card!['id']}';
    final shareMessage = 'You\'ve received a gift card! 🎁\nView your gift card here:\n$qrCodeUrl';

    Share.share(shareMessage);
  }

}
