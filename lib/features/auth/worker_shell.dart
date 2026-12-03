import 'package:flutter/material.dart';

import 'profile_page.dart';

class WorkerShell extends StatefulWidget {
  const WorkerShell({super.key});

  @override
  State<WorkerShell> createState() => _WorkerShellState();
}

class _WorkerShellState extends State<WorkerShell> {
  var _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        backgroundColor: Colors.white,
        title: Image.asset(
          'assets/images/safelog_wordmark.png',
          width: 120,
          semanticLabel: '세이프로그',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text('작업자', style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (_selectedTab) {
          2 => const ProfilePage(),
          1 => const Center(child: Text('내 제보 화면을 준비 중입니다.')),
          _ => const Center(child: Text('작업자 홈')),
        },
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            for (final (index, label) in ['홈', '내 제보', '내 정보'].indexed)
              Expanded(
                child: Semantics(
                  selected: _selectedTab == index,
                  child: TextButton(
                    onPressed: () => setState(() => _selectedTab = index),
                    style: TextButton.styleFrom(
                      foregroundColor: _selectedTab == index
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      backgroundColor: _selectedTab == index
                          ? const Color(0xFFEBF2FF)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: Text(label),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
