import 'package:flutter/material.dart';

class ReportCreatePage extends StatelessWidget {
  const ReportCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('이상 상황 제보', style: textTheme.headlineMedium),
            const SizedBox(height: 9),
            Text('사진과 상황을 함께 알려주세요.', style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
