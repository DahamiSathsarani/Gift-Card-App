import 'package:flutter/material.dart';
import 'package:frontend/theme/app_theme.dart'; 

class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.blueColor, AppColors.blackColor], 
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [AppColors.yellowColor, AppColors.orangeColor, AppColors.pinkColor, AppColors.purpleColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [AppColors.pinkColor, AppColors.purpleColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
