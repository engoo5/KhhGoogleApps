import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class AnswerButton extends StatelessWidget {
  final String text;
  final bool? isCorrect;
  final bool isSelected;
  final VoidCallback onTap;

  const AnswerButton({
    super.key,
    required this.text,
    this.isCorrect,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = Colors.white.withOpacity(0.15);
    Color borderColor = Colors.white30;

    if (isCorrect != null) {
      if (isCorrect!) {
        backgroundColor = AppColors.correctColor.withOpacity(0.8);
        borderColor = AppColors.correctColor;
      } else if (isSelected) {
        backgroundColor = AppColors.wrongColor.withOpacity(0.8);
        borderColor = AppColors.wrongColor;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          highlightColor: Colors.white10,
          splashColor: Colors.white24,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: [
                if (isCorrect == true)
                  BoxShadow(
                    color: AppColors.correctColor.withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 2,
                  )
                else if (isCorrect == false && isSelected)
                  BoxShadow(
                    color: AppColors.wrongColor.withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: Center(
              child: Text(
                text,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
