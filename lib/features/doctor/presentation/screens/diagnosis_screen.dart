// lib/features/doctor/presentation/screens/diagnosis_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';

import '../../../patient/data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Diagnosis Tab
// ─────────────────────────────────────────────────────────────────────────────

class DiagnosisTab extends StatefulWidget {
  final int patientId;

  const DiagnosisTab({
    super.key,
    required this.patientId,
  });

  @override
  State<DiagnosisTab> createState() => _DiagnosisTabState();
}

class _DiagnosisTabState extends State<DiagnosisTab> {
  List<Diagnosis> _diagnoses = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ✅ FIXED
  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final diagnoses =
          await apiService.getDiagnosesByPatient(widget.patientId);

      if (mounted) {
        setState(() {
          _diagnoses = diagnoses;
          _isLoading = false;
        });
      }
    } on DioException catch (e) {
      final err =
          e.error is ApiError ? e.error as ApiError : ApiError.fromDioError(e);

      if (mounted) {
        setState(() {
          _error = err.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _add() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => AddEditDiagnosisScreen(patientId: widget.patientId),
          ),
        )
        .then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.accent,
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _load,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        _diagnoses.isEmpty
            ? EmptyState(
                icon: Icons.medical_information_outlined,
                title: 'No diagnoses yet',
                action: ElevatedButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Diagnosis'),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: _diagnoses.length,
                itemBuilder: (ctx, i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DiagnosisCard(
                      diagnosis: _diagnoses[i],
                      onEdit: () => Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (_) => AddEditDiagnosisScreen(
                                patientId: widget.patientId,
                                diagnosis: _diagnoses[i],
                              ),
                            ),
                          )
                          .then((_) => _load()),
                      onDelete: () => _delete(_diagnoses[i]),
                      onStatusChange: (s) => _changeStatus(_diagnoses[i], s),
                    ),
                  );
                },
              ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            heroTag: 'diagnosis_fab',
            onPressed: _add,
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // ✅ FIXED
  Future<void> _delete(Diagnosis d) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Diagnosis'),
        content: Text('Delete "${d.conditionName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && d.id != null) {
      try {
        await apiService.deleteDiagnosis(d.id!);
        _load();
      } catch (e) {
        debugPrint(e.toString());
      }
    }
  }

  // ✅ FIXED
  Future<void> _changeStatus(Diagnosis d, String status) async {
    if (d.id == null) return;

    try {
      await apiService.patchDiagnosisStatus(d.id!, status);
      _load();
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Diagnosis Card
// ─────────────────────────────────────────────────────────────────────────────

class DiagnosisCard extends StatelessWidget {
  final Diagnosis diagnosis;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<String>? onStatusChange;

  const DiagnosisCard({
    super.key,
    required this.diagnosis,
    this.onEdit,
    this.onDelete,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final d = diagnosis;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.conditionName ?? 'Unknown Condition',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (d.priority != null) PriorityBadge(priority: d.priority!),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz,
                  size: 18,
                  color: AppColors.textHint,
                ),
                onSelected: (v) {
                  if (v == 'edit') onEdit?.call();
                  if (v == 'delete') onDelete?.call();
                  if (v == 'close') onStatusChange?.call('CLOSED');
                  if (v == 'open') onStatusChange?.call('OPEN');
                  if (v == 'active') onStatusChange?.call('ACTIVE');
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'open',
                    child: Text('Mark Open'),
                  ),
                  const PopupMenuItem(
                    value: 'active',
                    child: Text('Mark Active'),
                  ),
                  const PopupMenuItem(
                    value: 'close',
                    child: Text('Mark Closed'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (d.notes != null && d.notes!.isNotEmpty)
            Text(
              d.notes!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (d.status != null) StatusBadge(status: d.status!),
              const SizedBox(width: 8),
              const Spacer(),
              const Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: AppColors.textHint,
              ),
              const SizedBox(width: 4),
              Text(
                formatDate(d.diagnosisDate),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          if (d.doctorName != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 12,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 4),
                Text(
                  d.doctorName!,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add / Edit Diagnosis Screen
// ─────────────────────────────────────────────────────────────────────────────

class AddEditDiagnosisScreen extends StatefulWidget {
  final int patientId;
  final Diagnosis? diagnosis;

  const AddEditDiagnosisScreen({
    super.key,
    required this.patientId,
    this.diagnosis,
  });

  @override
  State<AddEditDiagnosisScreen> createState() => _AddEditDiagnosisScreenState();
}

class _AddEditDiagnosisScreenState extends State<AddEditDiagnosisScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _conditionCtrl;
  late TextEditingController _notesCtrl;
  late TextEditingController _doctorCtrl;
  late TextEditingController _dateCtrl;

  String _priority = 'NORMAL';
  String _status = 'OPEN';

  bool _isLoading = false;
  String? _error;

  bool get _isEditing => widget.diagnosis != null;

  @override
  void initState() {
    super.initState();

    final d = widget.diagnosis;

    _conditionCtrl = TextEditingController(text: d?.conditionName ?? '');

    _notesCtrl = TextEditingController(text: d?.notes ?? '');

    _doctorCtrl = TextEditingController(text: d?.doctorName ?? '');

    _dateCtrl = TextEditingController(
      text: d?.diagnosisDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    _priority = d?.priority ?? 'NORMAL';
    _status = d?.status ?? 'OPEN';
  }

  @override
  void dispose() {
    _conditionCtrl.dispose();
    _notesCtrl.dispose();
    _doctorCtrl.dispose();
    _dateCtrl.dispose();

    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final diag = Diagnosis(
      patientId: widget.patientId,
      conditionName: _conditionCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      doctorName:
          _doctorCtrl.text.trim().isEmpty ? null : _doctorCtrl.text.trim(),
      diagnosisDate: _dateCtrl.text.trim(),
      priority: _priority,
      status: _status,
    );

    try {
      if (_isEditing) {
        await apiService.updateDiagnosis(
          widget.diagnosis!.id!,
          diag,
        );
      } else {
        await apiService.createDiagnosis(diag);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on DioException catch (e) {
      final err =
          e.error is ApiError ? e.error as ApiError : ApiError.fromDioError(e);

      setState(() {
        _error = err.message;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Diagnosis' : 'Add Diagnosis',
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ErrorBanner(
                    message: _error!,
                    onDismiss: () => setState(() => _error = null),
                  ),
                ),
              TextFormField(
                controller: _conditionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Condition Name *',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _doctorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Doctor Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.tryParse(_dateCtrl.text) ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );

                  if (d != null) {
                    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(d);
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Diagnosis Date',
                  suffixIcon: Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: const [
                  'NORMAL',
                  'LOW',
                  'MEDIUM',
                  'HIGH',
                ]
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text(v),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _priority = v ?? 'NORMAL';
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  'OPEN',
                  'ACTIVE',
                  'CLOSED',
                ]
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text(v),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _status = v ?? 'OPEN';
                  });
                },
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _isEditing ? 'Update Diagnosis' : 'Add Diagnosis',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
