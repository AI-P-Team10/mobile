import 'package:flutter/material.dart';

class WorkerHomePlaceholder extends StatelessWidget {
  const WorkerHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('작업자 홈')),
      body: const Center(child: Text('로그인되었습니다.')),
    );
  }
}
