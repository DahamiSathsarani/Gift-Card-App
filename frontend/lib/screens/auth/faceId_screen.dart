import 'package:flutter/material.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:frontend/routes/routes.dart';
import 'package:flutter/services.dart';

class FaceIdLoginPage extends StatelessWidget {
  const FaceIdLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController pinController = TextEditingController();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),

                      ShaderMask(
                        shaderCallback: (Rect bounds) {
                          return AppGradients.secondaryGradient
                              .createShader(bounds);
                        },
                        child: const Icon(
                          FontAwesomeIcons.faceGrinBeam,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Login with Face ID',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),

                      const Text(
                        'Please put your phone in front of your face to log in..',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),

                      TextFormField(
                        controller: pinController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 4, 
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly, 
                        ],
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          hintText: 'Enter your PIN',
                          hintStyle: const TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              String pin = pinController.text;
                              
                              if (pin.length == 4) {
                                print('PIN entered: $pin');
                                // You can navigate or validate the PIN here
                                // For example: Navigator.pushNamed(context, '/home');
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter a 4-digit PIN')),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Face ID Button
                      Container(
                        width: 250,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border:
                              Border.all(width: 2, color: Colors.transparent),
                        ),
                        child: ShaderMask(
                          shaderCallback: (bounds) {
                            return AppGradients.secondaryGradient.createShader(
                              Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                            );
                          },
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide.none,
                              backgroundColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pushReplacementNamed(
                                  context, AppRoutes.fingerprint);
                            },
                            child: const Text(
                              'Use Touch ID',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
        ),
      ),
    );
  }
}
