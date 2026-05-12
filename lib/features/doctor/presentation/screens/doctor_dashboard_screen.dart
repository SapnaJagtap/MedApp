// lib/features/doctor/presentation/screens/doctor_dashboard_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/api/api_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../../patient/data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  bool _isLoading = true;
  DoctorDashboard? _dashboard;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await safeApiCall(() => apiService.getDoctorDashboard());
    if (mounted) {
      setState(() {
        _dashboard = result.data;
        _error = result.error;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        color: AppColors.accent,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accent))
            : _error != null
                ? _buildError()
                : _buildContent(),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_outlined,
                size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Unable to load dashboard',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final d = _dashboard;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          backgroundColor: AppColors.primary,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration:
                  const BoxDecoration(gradient: AppColors.primaryGradient),
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Good morning, Doctor',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white60),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dashboard',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            IconButton(
              icon:
                  const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Stats grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  StatCard(
                    label: 'Total Patients',
                    value: '${d?.totalPatients ?? 0}',
                    icon: Icons.people_outline,
                    color: AppColors.accent,
                  ),
                  StatCard(
                    label: 'Recent Patients',
                    value: '${d?.recentPatients.length ?? 0}',
                    icon: Icons.person_add_outlined,
                    color: AppColors.info,
                  ),
                  StatCard(
                    label: 'Activities',
                    value: '${d?.activity.length ?? 0}',
                    icon: Icons.timeline_outlined,
                    color: AppColors.warning,
                  ),
                  StatCard(
                    label: 'Snapshots',
                    value: '${d?.healthSnapshot?.length ?? 0}',
                    icon: Icons.health_and_safety_outlined,
                    color: AppColors.success,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Recent patients
              const SectionHeader(title: 'Recent Patients', action: 'View all'),
              const SizedBox(height: 12),

              if (d?.recentPatients.isEmpty ?? true)
                EmptyState(
                  icon: Icons.people_outline,
                  title: 'No recent patients',
                  subtitle: 'Patients you see recently will appear here',
                )
              else
                ...?d?.recentPatients.take(5).map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PatientSummaryTile(patient: p),
                      ),
                    ),

              const SizedBox(height: 28),

              // Activity
              if (d != null && d.activity.isNotEmpty) ...[
                const SectionHeader(title: 'Recent Activity'),
                const SizedBox(height: 12),
                ...d.activity.take(5).map((a) => _ActivityTile(activity: a)),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _PatientSummaryTile extends StatelessWidget {
  final dynamic patient;
  const _PatientSummaryTile({required this.patient});

  @override
  Widget build(BuildContext context) {
    final p = patient as Patient;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.accent.withOpacity(0.15),
            child: Text(
              p.firstName.isNotEmpty ? p.firstName[0].toUpperCase() : '?',
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.fullName, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  p.phone ?? p.email ?? 'No contact info',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (p.status != null) StatusBadge(status: p.status!),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final dynamic activity;
  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    final label = activity is Map
        ? (activity['description'] ?? activity['action'] ?? activity.toString())
        : activity.toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: AppColors.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label.toString(),
                  style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
