import 'package:flutter/material.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:frontend/routes/routes.dart';

class SelectionScreen extends StatelessWidget {
  const SelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0B001A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'starting'.tr() + '...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'select_merchant_receiver'.tr(),
              style: TextStyle(color: Colors.white60),
            ),
            SizedBox(height: 30),
            
            _buildOptionCard(
              context: context,
              title: 'receiver'.tr(),
              subtitle: 'select_receiver'.tr() + ',' + ' ' + 'buy_send_your_Card'.tr(),
              useGradientBackground: true,
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.selectReceiver);
              },
            ),
            SizedBox(height: 20),
            _buildOptionCard(
              context: context,
              title: 'merchant'.tr(),
              subtitle: 'select_merchant'.tr() + ',' + ' ' + 'keep_send_your_Card'.tr(),
              useGradientBackground: false,
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.selectMerchant2);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool useGradientBackground,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(3), 
        decoration: useGradientBackground
            ? null
            : BoxDecoration(
                gradient: AppGradients.secondaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
        child: Container(
          padding: EdgeInsets.all(20),
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: useGradientBackground ? AppGradients.secondaryGradient : AppGradients.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

}
