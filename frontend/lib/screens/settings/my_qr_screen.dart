import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:frontend/theme/app_gradients.dart';

class QRScreen extends StatelessWidget {
  final String profile_qr;
  final String fullName;

  const QRScreen({super.key, required this.profile_qr, required this.fullName});

  @override
  Widget build(BuildContext context) {
    final decodedBytes = base64Decode(profile_qr.split(',')[1]);

    // Get screen size
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width * 0.8; // 80% of the screen width
    final height = screenSize.height * 0.5; // 50% of the screen height

    return Scaffold(
      appBar: AppBar(
        title: const Text('My QR Code', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Hello, $fullName',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 20,),
            
            Expanded(
              child: Center(
                child: Image.memory(
                  decodedBytes,
                  width: width,  
                  height: height, 
                  fit: BoxFit.contain, 
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
