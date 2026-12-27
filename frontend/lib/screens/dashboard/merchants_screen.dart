import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/screens/merchant/gruped_by_category_screen.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/services/merchant_API/merchant_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/widgets/search_bar.dart';

class MerchantsScreen extends StatefulWidget {
  final Function(Map<String, dynamic> merchant)? onMerchantSelected;

  const MerchantsScreen({Key? key, this.onMerchantSelected}) : super(key: key);

  @override
  _MerchantScreenState createState() => _MerchantScreenState();
}

class _MerchantScreenState extends State<MerchantsScreen> {
  final List<String> bannerImages = [
    'assets/banner1.jpg',
    'assets/banner2.jpg',
    'assets/banner3.jpg',
  ];

  final List<Map<String, dynamic>> categories = [
    {'name': 'Fashion', 'icon': Icons.checkroom},
    {'name': 'Cosmetics', 'icon': Icons.brush},
    {'name': 'Salon', 'icon': Icons.cut},
    {'name': 'Sport & Fitness', 'icon': Icons.fitness_center},
    {'name': 'Toys & Stationary', 'icon': Icons.toys},
    {'name': 'Electronics', 'icon': Icons.devices},
    {'name': 'Supermarket', 'icon': Icons.shopping_cart},
    {'name': 'Entertainment', 'icon': Icons.movie},
  ];

  late PageController _pageController;
  late Timer _timer;

  String searchQuery = '';
  List<dynamic> filteredMerchants = [];
  List<dynamic> merchants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.98);
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_pageController.hasClients) {
        int nextPage = _pageController.page!.round() + 1;
        if (nextPage >= bannerImages.length) nextPage = 0;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
    fetchMerchants();
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> fetchMerchants() async {
    try {
      final response = await MerchantService().getMerchants();
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          merchants = data;
          filteredMerchants = data;
          isLoading = false;
        });
      } else {
        print('Failed to load merchants: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching merchants: $e');
      setState(() => isLoading = false);
    }
  }

  void filterMerchants(String query) {
    setState(() {
      searchQuery = query;
      filteredMerchants = merchants
          .where((merchant) =>
              merchant['name']
                  ?.toString()
                  .toLowerCase()
                  .contains(query.toLowerCase()) ??
              false)
          .toList();
    });
  }

  Widget buildCategory(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupedByCategoryScreen(categoryName: label),
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 32, // <-- Set fixed height
            width: 70,
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMerchantCard(Map<String, dynamic> merchant) {
    return GestureDetector(
      onTap: () {
        if (widget.onMerchantSelected != null) {
          widget.onMerchantSelected!(merchant);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias, 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image section
            AspectRatio(
              aspectRatio: 1.5, 
              child: merchant['image'] != null
                  ? Image.network(
                      merchant['image'],
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.grey[800],
                      child: Icon(Icons.store, color: Colors.white, size: 48),
                    ),
            ),
            // Store name
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Text(
                merchant['name'] ?? 'Merchant',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primaryGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : merchants.isEmpty
                  ? Center(
                      child: Text(
                        'there_are_no_registered_merchants'.tr(),
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: CustomSearchBar(
                              hintText: '${'search_merchants'.tr()}...',
                              onChanged: filterMerchants,
                            ),
                          ),
                          SizedBox(
                            height: 180,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: bannerImages.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      bannerImages[index],
                                      fit: BoxFit.cover,
                                      width: MediaQuery.of(context).size.width,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'categories'.tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GridView.count(
                              crossAxisCount: 4,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 12,
                              children: categories
                                  .map((category) =>
                                      buildCategory(category['name'], category['icon']))
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredMerchants.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.85,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                              ),
                              itemBuilder: (context, index) {
                                return buildMerchantCard(filteredMerchants[index]);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}
