import 'package:flutter/material.dart';

import '../components/bottom_nav.dart';
import 'Mahasiswa/dashboard_mahasiswa_section.dart';
import 'Mahasiswa/leaderboard_section.dart';
import 'Mahasiswa/lost_key_section.dart';
import 'Mahasiswa/profile_section.dart';
import 'Mahasiswa/report_section.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: selectedIndex,
            children: [
              DashboardSection(
                onNavigate: (index) => setState(() => selectedIndex = index),
              ),
              const LeaderboardSection(),
              const ReportSection(),
              const LostKeySection(),
              const ProfileSection(),
            ],
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          selectedIndex: selectedIndex,
          onTap: (index) => setState(() => selectedIndex = index),
        ),
      );
}
