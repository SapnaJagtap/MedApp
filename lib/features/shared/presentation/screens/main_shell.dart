// lib/features/shared/presentation/screens/main_shell.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../doctor/presentation/screens/doctor_dashboard_screen.dart';
import '../../../patient/presentation/screens/patient_list_screen.dart';
import '../../../nurse/presentation/screens/nurse_dashboard_screen.dart';
import '../../../billing/presentation/screens/billing_screen.dart';
import '../../../auth/presentation/screens/profile_screen.dart';

class MainShell extends StatefulWidget {
  final String role;
  final VoidCallback onLogout;
  const MainShell({super.key, required this.role, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  List<_NavItem> get _navItems {
    switch (widget.role.toUpperCase()) {
      case AppConstants.roleDoctor:
        return [
          _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
          _NavItem(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Patients'),
          _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long, label: 'Billing'),
          _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ];
      case AppConstants.roleNurse:
        return [
          _NavItem(icon: Icons.local_hospital_outlined, activeIcon: Icons.local_hospital, label: 'Station'),
          _NavItem(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Patients'),
          _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long, label: 'Billing'),
          _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ];
      default: // PATIENT
        return [
          _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
          _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ];
    }
  }

  List<Widget> get _pages {
    switch (widget.role.toUpperCase()) {
      case AppConstants.roleDoctor:
        return [
          const DoctorDashboardScreen(),
          const PatientListScreen(),
          const BillingScreen(),
          ProfileScreen(onLogout: widget.onLogout),
        ];
      case AppConstants.roleNurse:
        return [
          const NurseDashboardScreen(),
          const PatientListScreen(),
          const BillingScreen(),
          ProfileScreen(onLogout: widget.onLogout),
        ];
      default:
        return [
          const _PatientHomeScreen(),
          ProfileScreen(onLogout: widget.onLogout),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _navItems;
    final pages = _pages;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex.clamp(0, pages.length - 1),
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex.clamp(0, items.length - 1),
          onTap: (i) => setState(() => _selectedIndex = i),
          items: items.map((item) => BottomNavigationBarItem(
            icon: Icon(item.icon),
            activeIcon: Icon(item.activeIcon),
            label: item.label,
          )).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// Simple patient home (patients mostly view their own records)
class _PatientHomeScreen extends StatelessWidget {
  const _PatientHomeScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Health'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.health_and_safety_outlined, size: 64, color: AppColors.accent),
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome to MedApp',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Your health records, prescriptions and diagnoses are managed by your care team.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
