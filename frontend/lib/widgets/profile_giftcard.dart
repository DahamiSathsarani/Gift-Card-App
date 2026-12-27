import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart'; 

class ProfileGiftCard extends StatelessWidget {
  final Map<String, dynamic> card;
  final bool isSentCard;
  final bool isNew;
  final VoidCallback onView;
  final VoidCallback onClaim;

  const ProfileGiftCard({
    Key? key,
    required this.card,
    required this.isSentCard,
    required this.isNew,
    required this.onView,
    required this.onClaim,
  }) : super(key: key);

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
    final user = isSentCard ? card['receiver'] : card['sender'];
    final name = "${user?['first_name'] ?? ''} ${user?['last_name'] ?? ''}".trim();
    final profileUrl = user?['profile_picture'];
    final sentDate = card['sent_date'];
    final expireDate = card['expire_date'];

    final bool showAsUsed = isSentCard || !isNew;

    final buttonText = showAsUsed ? 'view'.tr() : 'claim'.tr();
    final VoidCallback buttonAction = showAsUsed ? onView : onClaim;
    final cardColor = showAsUsed ? Colors.grey.shade800 : AppColors.blueColor;

    return Card(
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: profileUrl != null ? NetworkImage(profileUrl) : null,
                  backgroundColor: Colors.white24,
                  child: profileUrl == null
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 10),
                Text(name.isNotEmpty ? name : 'unknown'.tr(),
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
                const Spacer(),
                if (buttonText.isNotEmpty)
                  GestureDetector(
                    onTap: buttonAction,
                    child: Container(
                      width: 100,
                      padding: EdgeInsets.symmetric(vertical: isNew ? 8 : 6),
                      decoration: BoxDecoration(
                        gradient: AppGradients.buttonGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Text(buttonText, style: const TextStyle(color: Colors.white)),
                    ),
                  ),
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
            Text("${formatDate(sentDate)} - ${formatDate(expireDate)}",
                style: const TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }
}
