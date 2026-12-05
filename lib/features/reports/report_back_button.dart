import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ReportBackButton extends StatelessWidget {
  const ReportBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 3),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).maybePop(),
      icon: SvgPicture.asset(
        'assets/images/report_back.svg',
        width: 7,
        height: 12,
        fit: BoxFit.fill,
      ),
    );
  }
}
