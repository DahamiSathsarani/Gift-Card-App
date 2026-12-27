import 'package:flutter/material.dart';
import 'package:frontend/theme/app_gradients.dart';

class StepProgressBar extends StatelessWidget {
  final int currentStep;
  final String type;

  const StepProgressBar({
    super.key,
    required this.currentStep,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    late final List<String> steps;
    late final List<IconData> icons;

    if (type == 'short') {
      steps = ['Merchant', 'Giftcard'];
      icons = [Icons.store, Icons.card_giftcard];
    } else {
      // Default to full path
      steps = ['Receiver', 'Merchant', 'Giftcard'];
      icons = [Icons.person, Icons.store, Icons.card_giftcard];
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(steps.length, (index) {
        final isCurrent = index == currentStep;
        final isPassed = index < currentStep;

        Widget stepIcon;

        if (isCurrent) {
          stepIcon = Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.secondaryGradient,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
              ),
              alignment: Alignment.center,
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return AppGradients.secondaryGradient.createShader(
                    Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                  );
                },
                child: Icon(
                  icons[index],
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          );
        } else if (isPassed) {
          stepIcon = Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.secondaryGradient,
            ),
            alignment: Alignment.center,
            child: Icon(
              icons[index],
              color: Colors.white,
              size: 26,
            ),
          );
        } else {
          stepIcon = Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[800],
            ),
            alignment: Alignment.center,
            child: Icon(
              icons[index],
              color: Colors.grey,
              size: 26,
            ),
          );
        }

        return Row(
          children: [
            Column(
              children: [
                stepIcon,
                const SizedBox(height: 4),
                Text(
                  steps[index],
                  style: TextStyle(
                    color: isPassed || isCurrent ? Colors.white : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (index < steps.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  width: 30,
                  height: 2,
                  color: Colors.grey[700],
                ),
              ),
          ],
        );
      }),
    );
  }
}

