// lib/features/patient/presentation/screens/patient_detail_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/api/api_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';
import 'add_edit_patient_screen.dart';
import '../../../doctor/presentation/screens/diagnosis_screen.dart';
import '../../../doctor/presentation/screens/prescription_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final int patientId;
  const PatientDetailScreen({super.key, required this.patientId});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Patient? _patient;
  Vitals? _vitals;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final results = await Future.wait([
      safeApiCall(() => apiService.getPatient(widget.patientId)),
      safeApiCall(() => apiService.getPatientCurrentVitals(widget.patientId)),
    ]);

    final patientResult = results[0] as ApiResult<Patient>;
    final vitalsResult = results[1] as ApiResult<Vitals>;

    if (mounted) {
      setState(() {
        _patient = patientResult.data;
        _vitals = vitalsResult.data;
        _error = patientResult.error;
        _isLoading = false;
      });
    }
  }

  Future<void> _deletePatient() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Patient'),
        content: Text(
            'Are you sure you want to delete ${_patient?.fullName ?? 'this patient'}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await safeApiCall(() => apiService.deletePatient(widget.patientId));
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: AppColors.accent)));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
          ],
        )),
      );
    }

    final p = _patient!;
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.primaryGradient),
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Text(
                            p.firstName.isNotEmpty
                                ? p.firstName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.fullName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              if (p.status != null)
                                StatusBadge(status: p.status!),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                onPressed: () => Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                          builder: (_) => AddEditPatientScreen(patient: p)),
                    )
                    .then((_) => _loadData()),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (v) {
                  if (v == 'delete') _deletePatient();
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete Patient',
                          style: TextStyle(color: AppColors.error))),
                ],
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              indicatorColor: AppColors.accent,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Profile'),
                Tab(text: 'Diagnoses'),
                Tab(text: 'Rx'),
                Tab(text: 'Vitals'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _ProfileTab(patient: p, vitals: _vitals),
            DiagnosisTab(patientId: p.id!),
            PrescriptionTab(patientId: p.id!),
            const Center(
              child: Text('Vitals Tab Coming Soon'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final Patient patient;
  final Vitals? vitals;
  const _ProfileTab({required this.patient, this.vitals});

  @override
  Widget build(BuildContext context) {
    final p = patient;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _Section(
            title: 'Personal Information',
            children: [
              InfoRow(
                  label: 'Full Name',
                  value: p.fullName,
                  icon: Icons.person_outline),
              InfoRow(
                  label: 'Gender', value: p.gender, icon: Icons.wc_outlined),
              InfoRow(
                  label: 'Date of Birth',
                  value: formatDate(p.dateOfBirth),
                  icon: Icons.cake_outlined),
              InfoRow(
                  label: 'Phone', value: p.phone, icon: Icons.phone_outlined),
              InfoRow(
                  label: 'Email', value: p.email, icon: Icons.email_outlined),
              InfoRow(
                  label: 'Address',
                  value: p.address,
                  icon: Icons.location_on_outlined),
            ],
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Hospital Details',
            children: [
              InfoRow(
                  label: 'Status',
                  value: p.status,
                  icon: Icons.circle_outlined),
              InfoRow(label: 'Ward', value: p.wardId, icon: Icons.bed_outlined),
              InfoRow(
                  label: 'Priority',
                  value: p.priority,
                  icon: Icons.priority_high_outlined),
              InfoRow(
                  label: 'Registered',
                  value: formatDateTime(p.createdAt),
                  icon: Icons.calendar_today_outlined),
            ],
          ),
          if (vitals != null) ...[
            const SizedBox(height: 16),
            _Section(
              title: 'Current Vitals',
              children: [
                InfoRow(
                    label: 'Blood Pressure',
                    value: vitals!.bloodPressureSystolic != null
                        ? '${vitals!.bloodPressureSystolic!.toInt()}/${vitals!.bloodPressureDiastolic?.toInt()} mmHg'
                        : null),
                InfoRow(
                    label: 'Heart Rate',
                    value: vitals!.heartRate != null
                        ? '${vitals!.heartRate!.toInt()} bpm'
                        : null),
                InfoRow(
                    label: 'Temperature',
                    value: vitals!.temperature != null
                        ? '${vitals!.temperature!.toStringAsFixed(1)} °C'
                        : null),
                InfoRow(
                    label: 'SpO2',
                    value: vitals!.oxygenSaturation != null
                        ? '${vitals!.oxygenSaturation!.toInt()}%'
                        : null),
                InfoRow(
                    label: 'Weight',
                    value:
                        vitals!.weight != null ? '${vitals!.weight} kg' : null),
                InfoRow(
                    label: 'Recorded',
                    value: formatDateTime(vitals!.recordedAt)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: AppColors.textSecondary)),
          const Divider(height: 16),
          ...children,
        ],
      ),
    );
  }
}
