import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/services/transaction_API/transaction_service.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/gradient_button.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  List<dynamic> cartItems = [];
  Set<int> selectedIndexes = {};
  bool isSelectAll = true;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCartGiftcards();
  }

  Future<void> fetchCartGiftcards() async {
    String? senderMobile = await _secureStorage.read(key: 'phone');

    if (senderMobile == null || senderMobile.isEmpty) {
      setState(() {
        cartItems = [];
        isLoading = false;
      });
      return;
    }

    final result = await GiftcardService().getCartGiftcards(senderMobile);

    setState(() {
      cartItems = result ?? [];
      selectedIndexes =
          List.generate(cartItems.length, (index) => index).toSet();
      isLoading = false;
    });
  }

  double get subtotal => selectedIndexes.fold(0.0, (sum, index) {
        final item = cartItems[index];
        final amount = double.tryParse(item['amount'].toString()) ?? 0.0;
        final quantity = item['quantity'] ?? 1;
        return sum + (amount * quantity);
      });

  double get discount => 0.0;
  double get total => subtotal - discount;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (cartItems.isEmpty) {
      return Center(child: Text('your_cart_empty'.tr(), style: TextStyle(color: Colors.white)));
    }

    return Stack(
      children: [
        Column(
          children: [
            CheckboxListTile(
              title: Text(
                "select_all".tr(),
                style: TextStyle(color: Colors.white),
              ),
              value: selectedIndexes.length == cartItems.length,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    selectedIndexes =
                        List.generate(cartItems.length, (i) => i).toSet();
                  } else {
                    selectedIndexes.clear();
                  }
                });
              },
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  final giftcardId = item['id'] as int;
                  final receiver = item['receiver'] ?? {};
                  final merchant = item['merchant'] ?? {};

                  final image = receiver['profile_image'] ??
                      'assets/images/default_gift.png';
                  final receiver_name =
                      '${receiver['first_name'] ?? ''} ${receiver['last_name'] ?? ''}'
                          .trim();
                  final merchant_name = merchant['name'] ?? 'Unknown';
                  final message = item['message'] ?? '';
                  final amount =
                      double.tryParse(item['amount'].toString()) ?? 0.0;
                  final quantity = item['quantity'] ?? 1;

                  return Row(
                    children: [
                      Checkbox(
                        value: selectedIndexes.contains(index),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              selectedIndexes.add(index);
                            } else {
                              selectedIndexes.remove(index);
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: buildCartItemCard(
                          image: image,
                          receiver_name: receiver_name,
                          merchant_name: merchant_name,
                          message: message,
                          amount: amount,
                          quantity: quantity,
                           onDelete: () => _handleDelete(context, giftcardId),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        DraggableScrollableSheet(
          initialChildSize: 0.15,
          minChildSize: 0.15,
          maxChildSize: 0.4,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
              ),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text("cart_summary".tr(),
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  buildSummaryRow("Subtotal", subtotal),
                  buildSummaryRow("Discount", discount),
                  buildSummaryRow("Promo Code", 0.0),
                  const Divider(),
                  buildSummaryRow("Total", total, isTotal: true),
                  const SizedBox(height: 12),
                  GradientButton(
                    text: 'checkout'.tr(),
                    onPressed: () {
                      handleCheckout();
                    },
                  ),
                ],
              ),
            );
          },
        )
      ],
    );
  }

  Widget buildSummaryRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: isTotal ? 16 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.w400)),
          Text("${'lkr'.tr()} ${value.toStringAsFixed(2)}",
              style: TextStyle(
                  fontSize: isTotal ? 16 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.w500)),
        ],
      ),
    );
  }

  Widget buildCartItemCard({
    required String image,
    required String receiver_name,
    required String merchant_name,
    required String message,
    required double amount,
    required int quantity,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blueColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundImage: AssetImage(image),
            radius: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  receiver_name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(message,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 6),
                Text("${'qty'.tr()}: $quantity",
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${'lkr'.tr()} ${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: AppColors.yellowColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                merchant_name,
                style: const TextStyle(
                    color: AppColors.yellowColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: onDelete,
                child:
                    Icon(Icons.delete, color: Colors.grey.shade300, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleDelete(BuildContext context, int giftcardId) async {
    try {
      await GiftcardService().updateGiftcardField(
        giftcardId: giftcardId,
        field: 'status',
        value: "DELETED",
      );

      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        title: 'Success',
        desc: 'Gift card has been deleted successfully!',
        btnOkOnPress: () {}, 
      ).show().then((_) {
        fetchCartGiftcards(); 
      });
    } catch (e) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.topSlide,
        title: 'Error',
        desc: 'Failed to delete the gift card. Please try again.',
        btnOkOnPress: () {}, 
      ).show();
    }
  }

  Future<void> handleCheckout() async {
    String? senderMobile = await _secureStorage.read(key: 'phone');
    if (senderMobile == null || senderMobile.isEmpty) return;

    List<int> selectedGiftcards =
        selectedIndexes.map((index) => cartItems[index]['id'] as int).toList();
    if (selectedGiftcards.isEmpty) return;

    int merchantId = cartItems[selectedIndexes.first]['merchant']['id'];

    final result = await TransactionService().createTransaction(
      senderMobile: senderMobile,
      merchantId: merchantId,
      total: total,
      giftcards: selectedGiftcards,
    );

    if (result != null) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('success'.tr()),
          content: Text('payment_successful'.tr()),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardPage(initialIndex: 1),
                  ),
                );
              },
              child: Text('ok'.tr()),
            ),
          ],
        ),
      );
    }
  }
}
