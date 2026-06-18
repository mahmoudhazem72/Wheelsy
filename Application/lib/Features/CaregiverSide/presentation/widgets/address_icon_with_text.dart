import 'package:flutter/material.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/themes/app_styles.dart';
import 'address_icon.dart';

class AddressIconWithText extends StatelessWidget {
  const AddressIconWithText({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AddressIcon(),
        const SizedBox(width: 16),
         Text(
          "Address",
          style:AppStyles.styleW600Navy17(context).copyWith(color: AppColors.secondaryColor2),
        ),
      ],
    );
  }
}


