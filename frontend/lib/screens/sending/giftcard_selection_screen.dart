import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/services/giftcard_API/giftcard_service.dart';
import 'package:frontend/services/merchant_API/merchant_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/gradient_button.dart';
import 'package:frontend/widgets/progress_bar.dart';

class GiftCardSelectionScreen extends StatefulWidget {
  final int merchantId;
  final int giftCardId;
  final String type;

  const GiftCardSelectionScreen(
      {required this.merchantId, required this.giftCardId, required this.type});

  @override
  _GiftCardSelectionScreenState createState() =>
      _GiftCardSelectionScreenState();
}

class _GiftCardSelectionScreenState extends State<GiftCardSelectionScreen> {
  String? _amountErrorText;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  List<int> suggestedAmounts = [1000, 2000, 5000, 10000];
  List categories = [];
  List designs = [];
  int selectedCategoryId = -1;
  int selectedDesignIndex = -1;
  String merchantImage = '';

  int get currentStep {
    if (widget.type == 'full') {
      return 2;
    } else {
      return 1;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchMerchantDetails(widget.merchantId);
    fetchCategories();
  }

  Future<void> fetchMerchantDetails(int id) async {
    final response = await MerchantService().getMerchantById(id);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        merchantImage = data['image'] ?? '';
      });
    } else {
      print('Failed to fetch merchant details');
    }
  }

  Future<void> fetchCategories() async {
    final response = await GiftcardService().getGiftcardCategories();

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      setState(() {
        categories = data;
        selectedCategoryId = data[0]['id'];
        designs = data[0]['category_designs'];
      });
    } else {
      print('Failed to load categories');
    }
  }

  void onCategorySelected(int id) {
    final category = categories.firstWhere((cat) => cat['id'] == id);
    setState(() {
      selectedCategoryId = id;
      designs = category['category_designs'];
      selectedDesignIndex = -1;
    });
  }

  Widget buildGradientBorder({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.secondaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text("Select Gift Card"),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              StepProgressBar(currentStep: currentStep, type: widget.type),
              const SizedBox(height: 16),
              merchantImage.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        merchantImage,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Wrap(
                spacing: 6,
                runSpacing: 0,
                children: suggestedAmounts.map((amount) {
                  final isSelected =
                      _amountController.text == amount.toString();

                  return ChoiceChip(
                    label: Text(
                      "$amount LKR",
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.grey,
                    backgroundColor: AppColors.grayColor,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.pinkColor
                            : Colors.transparent,
                        width: 1.2,
                      ),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _amountController.text = amount.toString();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter Amount',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  suffixText: 'LKR',
                  suffixStyle: const TextStyle(color: Colors.white),
                  filled: true,
                  fillColor: AppColors.grayColor,
                  errorText: _amountErrorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.pinkColor, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((category) {
                    final isSelected = selectedCategoryId == category['id'];
                    final card = Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          category['icon'] != null
                              ? Image.network(
                                  category['icon'],
                                  height: 30,
                                  width: 30,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.card_giftcard,
                                          color: Colors.white),
                                )
                              : const Icon(Icons.card_giftcard,
                                  color: Colors.white, size: 30),
                          const SizedBox(width: 8),
                          Text(
                            category['category_name'],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    );

                    return GestureDetector(
                      onTap: () => onCategorySelected(category['id']),
                      child:
                          isSelected ? buildGradientBorder(child: card) : card,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: designs.length,
                  itemBuilder: (context, index) {
                    final imageWidget = Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: Image.network(
                        designs[index]['design'],
                        height: 100,
                        width: 180,
                        fit: BoxFit.cover,
                      ),
                    );

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDesignIndex = index;
                        });
                      },
                      child: selectedDesignIndex == index
                          ? buildGradientBorder(child: imageWidget)
                          : imageWidget,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _messageController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Write your message',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true,
                  fillColor: AppColors.grayColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.pinkColor, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: 'add_to_cart'.tr(),
                onPressed: () => handleAddToCart(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> handleAddToCart(BuildContext context) async {
    setState(() {
      _amountErrorText = null;
    });

    final selectedDesignId =
        selectedDesignIndex >= 0 ? designs[selectedDesignIndex]['id'] : null;

    if (_amountController.text.isEmpty) {
      setState(() {
        _amountErrorText = 'Please enter a gift card amount';
      });
      return;
    }

    int? amount;
    try {
      amount = int.parse(_amountController.text);
      if (amount <= 0) throw FormatException();
    } catch (_) {
      setState(() {
        _amountErrorText = 'Please enter a valid numeric amount';
      });
      return;
    }

    if (selectedDesignId == null) {
      Fluttertoast.showToast(
          msg: 'Please select giftcard design',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
      );
      return;
    }

    final success = await GiftcardService().addToCartGiftcard(
      id: widget.giftCardId,
      amount: amount,
      categoryDesignId: selectedDesignId,
      message: _messageController.text,
    );

    if (success) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.topSlide,
        title: 'Success',
        desc: 'Gift card added to cart successfully.',
        btnOkOnPress: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DashboardPage(initialIndex: 5),
            ),
          );
        },
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.scale,
        title: 'Failed',
        desc: 'Failed to add gift card to cart. Please try again.',
        btnOkOnPress: () {},
      ).show();
    }
  }
}
