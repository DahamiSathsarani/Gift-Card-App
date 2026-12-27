import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:frontend/services/merchant_API/merchant_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/search_bar.dart';

class GroupedByCategoryScreen extends StatefulWidget {
  final String categoryName;

  const GroupedByCategoryScreen({Key? key, required this.categoryName})
      : super(key: key);

  @override
  _GroupedByCategoryScreenState createState() =>
      _GroupedByCategoryScreenState();
}

class _GroupedByCategoryScreenState extends State<GroupedByCategoryScreen> {
  List<dynamic> merchants = [];
  List<dynamic> filteredMerchants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCategoryMerchants();
  }

  Future<void> fetchCategoryMerchants() async {
    try {
      final response = await MerchantService().getMerchantsByCategory();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final categoryData = data.firstWhere(
          (item) => item['category'] == widget.categoryName,
          orElse: () => {'merchants': []},
        );

        setState(() {
          merchants = categoryData['merchants'];
          filteredMerchants = merchants;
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

  void _filterMerchants(String query) {
    setState(() {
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

  Widget buildMerchantCard(Map<String, dynamic> merchant) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.categoryName,
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CustomSearchBar(
                      hintText: '${'search_merchants'.tr()}...',
                      onChanged: _filterMerchants,
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: filteredMerchants.isEmpty
                          ? Center(
                              child: Text(
                                'no_merchants'.tr(),
                                style: TextStyle(color: Colors.white),
                              ),
                            )
                          : GridView.builder(
                              itemCount: filteredMerchants.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.85,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                              ),
                              itemBuilder: (context, index) {
                                return buildMerchantCard(
                                    filteredMerchants[index]);
                              },
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
