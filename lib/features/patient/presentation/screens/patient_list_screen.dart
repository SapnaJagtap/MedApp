// lib/features/patient/presentation/screens/patient_list_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/api/api_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';
import 'patient_detail_screen.dart';
import 'add_edit_patient_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  final _searchController = TextEditingController();
  List<Patient> _patients = [];
  bool _isLoading = true;
  String? _error;
  String? _statusFilter;
  int _page = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final _scrollController = ScrollController();

  static const _statuses = ['ACTIVE', 'INACTIVE', 'PENDING'];

  @override
  void initState() {
    super.initState();
    _loadPatients();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _onSearchChanged() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _loadPatients(reset: true);
    });
  }

  Future<void> _loadPatients({bool reset = false}) async {
    if (reset) {
      setState(() {
        _page = 0;
        _hasMore = true;
        _patients = [];
        _isLoading = true;
        _error = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    final query = _searchController.text.trim();
    final result = query.isEmpty
        ? await safeApiCall(() => apiService.getPatients(
              search: query.isEmpty ? null : query,
              status: _statusFilter,
              page: _page,
            ))
        : await safeApiCall(() => apiService.searchPatients(query));

    if (mounted) {
      setState(() {
        if (result.error != null) {
          _error = result.error;
        } else {
          final newData = result.data ?? [];
          if (reset) {
            _patients = newData;
          } else {
            _patients.addAll(newData);
          }
          _hasMore = newData.length >= 20;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _isLoadingMore) return;
    setState(() {
      _isLoadingMore = true;
      _page++;
    });
    final result = await safeApiCall(() => apiService.getPatients(
          status: _statusFilter,
          page: _page,
        ));
    if (mounted) {
      setState(() {
        _isLoadingMore = false;
        if (result.data != null) {
          _patients.addAll(result.data!);
          _hasMore = result.data!.length >= 20;
        }
      });
    }
  }

  void _openPatient(Patient p) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
              builder: (_) => PatientDetailScreen(patientId: p.id!)),
        )
        .then((_) => _loadPatients(reset: true));
  }

  void _addPatient() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (_) => const AddEditPatientScreen()),
        )
        .then((_) => _loadPatients(reset: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addPatient,
            tooltip: 'Add Patient',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search patients...',
                  onChanged: (_) {},
                  onClear: () => _loadPatients(reset: true),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _statusFilter == null,
                        onTap: () {
                          setState(() => _statusFilter = null);
                          _loadPatients(reset: true);
                        },
                      ),
                      const SizedBox(width: 8),
                      ..._statuses.map((s) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _FilterChip(
                              label: s,
                              selected: _statusFilter == s,
                              onTap: () {
                                setState(() => _statusFilter =
                                    _statusFilter == s ? null : s);
                                _loadPatients(reset: true);
                              },
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent))
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                                onPressed: () => _loadPatients(reset: true),
                                child: const Text('Retry')),
                          ],
                        ),
                      )
                    : _patients.isEmpty
                        ? EmptyState(
                            icon: Icons.people_outline,
                            title: 'No patients found',
                            subtitle: 'Try adjusting your search or filters',
                            action: ElevatedButton.icon(
                              onPressed: _addPatient,
                              icon: const Icon(Icons.add),
                              label: const Text('Add Patient'),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                            itemCount:
                                _patients.length + (_isLoadingMore ? 1 : 0),
                            itemBuilder: (ctx, i) {
                              if (i >= _patients.length) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(
                                        color: AppColors.accent),
                                  ),
                                );
                              }
                              final p = _patients[i];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PatientCard(
                                    patient: p, onTap: () => _openPatient(p)),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPatient,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Patient'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const _PatientCard({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = patient;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primary.withOpacity(0.08),
              child: Text(
                p.firstName.isNotEmpty ? p.firstName[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.fullName,
                          style: Theme.of(context).textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (p.status != null)
                        StatusBadge(status: p.status!, fontSize: 11),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (p.phone != null)
                    Text(p.phone!,
                        style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (p.wardId != null) ...[
                        const Icon(Icons.bed_outlined,
                            size: 14, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Text(p.wardId!,
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(width: 12),
                      ],
                      if (p.priority != null)
                        PriorityBadge(priority: p.priority!),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textHint, size: 20),
          ],
        ),
      ),
    );
  }
}
