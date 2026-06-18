import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/constants/app_constants.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class AnimatedTitle extends StatelessWidget {
  const AnimatedTitle({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: [
            AppColors.kWhite,
            AppColors.secondaryColor1.withOpacity(0.9),
            AppColors.kWhite,
          ],
          stops: const [0.0, 0.5, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds);
      },
      child: Text(
       AppConstants.appName,
        style: AppStyles.styleW900WhiteWithShadow48(context),
      ),
    );
  }
}
