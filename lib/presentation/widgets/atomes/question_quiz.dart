import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../utils/text_formatter.dart';
import '../../styles/couleurs.dart';
import '../../styles/polices.dart';

/**
 * @brief belle case contenant une question du quiz
 */
class QuestionQuiz extends StatelessWidget {
  final String question;

  const QuestionQuiz({
    required this.question,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: key,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      padding: EdgeInsets.symmetric(vertical: 2.h),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppCouleurs.gris,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: TextFormatter.formatterTexte(
          question,
          AppCouleurs.blanc,
          baseStyle: AppPolices.paragrapheTexte,
        ),
      ),
    );
  }
}
