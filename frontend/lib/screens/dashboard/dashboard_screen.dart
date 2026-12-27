import 'package:flutter/material.dart';
import 'package:frontend/screens/dashboard/home_screen.dart';
import 'package:frontend/screens/dashboard/my_giftcards_screen.dart';
import 'package:frontend/screens/dashboard/merchants_screen.dart';
import 'package:frontend/screens/dashboard/profile_screen.dart';
import 'package:frontend/screens/dashboard/top%20menu/cart_screen.dart';
import 'package:frontend/screens/dashboard/top%20menu/notifications_screen.dart';
import 'package:frontend/theme/app_gradients.dart';

class DashboardPage extends StatefulWidget {
  final int initialIndex;
  const DashboardPage({super.key, this.initialIndex = 0});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  int _bottomNavIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    _screens = [
      HomeScreen(),
      MyGiftCardsScreen(),
      MerchantsScreen(),
      ProfileScreen(), 
      NotificationsScreen(), 
      CartScreen(), 
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopNavbar(),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavbar(),
    );
  }

  Widget _buildTopNavbar() {
    bool isNotificationActive = _currentIndex == 4;
    bool isCartActive = _currentIndex == 5;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
             onPressed: () {
              setState(() {
                _currentIndex = 4; 
              });
            },
            icon: Stack(
              alignment: Alignment.center,
              children: [
                if (isNotificationActive)
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.secondaryGradient,
                    ),
                  ),
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isNotificationActive ? Colors.black : Colors.white.withOpacity(0.3),
                  ),
                  child: isNotificationActive
                      ? ShaderMask(
                          shaderCallback: (bounds) =>
                              AppGradients.secondaryGradient.createShader(bounds),
                          child: const Icon(Icons.notifications, color: Colors.white, size: 30),
                        )
                      : const Icon(Icons.notifications, color: Colors.white, size: 30),
                ),
              ],
            ),
          ),
          
          IconButton(
            onPressed: () {
              setState(() {
                _currentIndex = 5; 
              });
            },
            icon: Stack(
              alignment: Alignment.center,
              children: [
                if (isCartActive)
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.secondaryGradient,
                    ),
                  ),
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCartActive ? Colors.black : Colors.white.withOpacity(0.3),
                  ),
                  child: isCartActive
                      ? ShaderMask(
                          shaderCallback: (bounds) =>
                              AppGradients.secondaryGradient.createShader(bounds),
                          child: const Icon(Icons.shopping_cart, color: Colors.white, size: 30),
                        )
                      : const Icon(Icons.shopping_cart, color: Colors.white, size: 30),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavbar() {
    return Theme(
      data: Theme.of(context).copyWith(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.black,
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white54,
          currentIndex: _bottomNavIndex,
          type: BottomNavigationBarType.fixed,
          onTap: (int index) {
            setState(() {
              _bottomNavIndex = index;
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded, size: 30),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.card_giftcard, size: 30),
              label: 'Giftcards',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag, size: 30),
              label: 'Merchants',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person, size: 30),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
