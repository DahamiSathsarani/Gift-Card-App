// lib/routes/routes.dart
import 'package:flutter/material.dart';
import 'package:frontend/enums/otp_verify_type.dart';
import 'package:frontend/screens/auth/reset_password_screen.dart';
import 'package:frontend/screens/loading/splash_screen.dart';
import 'package:frontend/screens/loading/homepage.dart';
import 'package:frontend/screens/auth/login_screen.dart';
import 'package:frontend/screens/auth/fingerprint_screen.dart';
import 'package:frontend/screens/auth/faceId_screen.dart';
import 'package:frontend/screens/auth/mobile_screen.dart';
import 'package:frontend/screens/auth/otp_screen.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/screens/settings/password_security_screen.dart';
import 'package:frontend/screens/settings/profile_setup_screen.dart';
import 'package:frontend/screens/sending/selection_screen.dart';
import 'package:frontend/screens/sending/receiver_selection_screen.dart';
import 'package:frontend/screens/settings/delete_reason_screen.dart';
import 'package:frontend/screens/settings/my_qr_screen.dart';
import 'package:frontend/screens/sending/qr_scanner_screen.dart';
import 'package:frontend/screens/sending/receiver_details_screen.dart';
import 'package:frontend/screens/sending/merchant_selection_screen.dart';
import 'package:frontend/screens/sending/giftcard_selection_screen.dart';
import 'package:frontend/widgets/contact_list.dart';
import 'package:frontend/screens/sending/sending path 2/merchant_selection_screen2.dart';
import 'package:frontend/screens/sending/confirmation_screen.dart';
import 'package:frontend/screens/sending/selecting receiver/receiver_selection_screen2.dart';
import 'package:frontend/screens/redeem/giftcard_qr_screen.dart';
import 'package:frontend/widgets/language_selector.dart';
import 'package:frontend/widgets/report_dialog.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String login = '/login';
  static const String fingerprint = '/fingerprint';
  static const String faceId = '/faceId';
  static const String mobileVerify = '/mobileVerify';
  static const String otpVerify = '/otpVerify'; 
  static const String dashboard = '/dashboard';
  static const String profileSetup = '/profileSetup';
  static const String sendingSelection = '/sendingSelection';
  static const String passwordSecurity = '/passwordSecurity';
  static const String selectReceiver = '/selectReceiver';
  static const String deleteReason = '/deleteReason';
  static const String myQrCode = '/myQrCode';
  static const String resetPassword = '/resetPassword';
  static const String qrScanner = '/qrScanner';
  static const String receiverDetails = '/receiverDetails';
  static const String selectMerchant = '/selectMerchant';
  static const String giftCardSelection = '/giftCardSelection';
  static const String contactList = '/contactList';
  static const String selectMerchant2 = '/selectMerchant2';
  static const String confirmGiftcard = '/confirmGiftcard';
  static const String selectReceiver2 = '/selectReceiver2';
  static const String giftcardQrCode = '/giftcardQrCode';
  static const String reportDialog = '/reportDialog';
  static const String languageSelector = '/languageSelector';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const Homepage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case fingerprint:
        return MaterialPageRoute(builder: (_) => FingerprintLoginPage());
      case faceId:
        return MaterialPageRoute(builder: (_) => FaceIdLoginPage());
      case AppRoutes.mobileVerify:
        final type = settings.arguments as OTPVerifyPageType;
        return MaterialPageRoute(
          builder: (_) => MobileNumberPage(pageType: type),
        );
      case dashboard:
        return MaterialPageRoute(builder: (_) => DashboardPage());
      case otpVerify:
        final args = settings.arguments as Map<String, dynamic>;
        final String phoneNumber = args['phoneNumber'];
        final OTPVerifyPageType type = args['type'];
        return MaterialPageRoute(
          builder: (_) => OTPInputPage(phoneNumber: phoneNumber, pageType: type),  
        );
      case profileSetup:
        final String phoneNumber = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ProfileSetupPage(phoneNumber: phoneNumber),  
        );
      case passwordSecurity:
        return MaterialPageRoute(builder: (_) => PasswordSecurityScreen());
      case sendingSelection:
        return MaterialPageRoute(builder: (_) => SelectionScreen());
      case selectReceiver:
        return MaterialPageRoute(builder: (_) => ReceiverSelectionScreen());
      case deleteReason:
        final String mobileNumber = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => DeleteReasonScreen(mobileNumber: mobileNumber),  
        );
      case AppRoutes.myQrCode:
        final args = settings.arguments as Map<String, dynamic>;
        final String profile_qr = args['profile_qr'] ?? '';
        final String fullName = args['fullName'] ?? ''; 
        return MaterialPageRoute(
          builder: (_) => QRScreen(profile_qr: profile_qr, fullName: fullName),
        );
      case resetPassword:
        final String phoneNumber = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordPage(phoneNumber: phoneNumber),  
        );
      case qrScanner:
        return MaterialPageRoute(builder: (_) => QRScannerScreen());
      case contactList:
        return MaterialPageRoute(builder: (_) => ContactListScreen());
      case receiverDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ReceiverDetailsScreen(
            mobileNumber: args['number'],
            displayName: args['name'],
          ),
        );
      case selectMerchant:
        final giftcardId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => MerchantSelectionScreen(giftcardId: giftcardId),
        );
      case selectMerchant2:
        return MaterialPageRoute(builder: (_) => MerchantSelectionScreen2());
      case giftCardSelection:
        final args = settings.arguments as Map<String, dynamic>;
        final int giftcardId = args['giftcardId'];
        final int merchantId = args['merchantId'];
        final String type = args['type'];
        return MaterialPageRoute(
          builder: (_) => GiftCardSelectionScreen(giftCardId: giftcardId, merchantId: merchantId, type: type),
        );
      case confirmGiftcard:
        final giftcardId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => CardConfirmationScreen(giftcardId: giftcardId),
        );
      case selectReceiver2:
        final giftcardId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => ReceiverSelectionScreen2(giftcardId: giftcardId),
        );
      case giftcardQrCode:
        final giftcard_qr = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => GiftcardQRScreen(giftcard_qr: giftcard_qr),
        );
      case reportDialog:
        return MaterialPageRoute(builder: (_) => ReportDialog());
      case languageSelector:
        return MaterialPageRoute(builder: (_) => LanguageSelectionScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('No route defined')),
          ),
        );
    }
  }
}
