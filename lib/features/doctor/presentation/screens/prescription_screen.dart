// lib/features/doctor/presentation/screens/prescription_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_client.dart';
import '../../../patient/data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';

// ── Tab used inside PatientDetail ─────────────────────────────────────────────

class PrescriptionTab extends StatefulWidget {
  final int patientId;
  const PrescriptionTab({super.key, required this.patientId});

  @override
  State<PrescriptionTab> createState() => _PrescriptionTabState();
}

class _PrescriptionTabState extends State<PrescriptionTab> {
  List<Prescription> _prescriptions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await safeApiCall(
        () => apiService.getPrescriptionsByPatient(widget.patientId));
    if (mounted) {
      setState(() {
        _prescriptions = result.data ?? [];
        _error = result.error?.message;
        _isLoading = false;
      });
    }
  }

  void _add() {
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) =>
              AddEditPrescriptionScreen(patientId: widget.patientId),
        ))
        .then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    if (_error != null)
      return Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('Retry')),
        ],
      ));

    return Stack(
      children: [
        _prescriptions.isEmpty
            ? EmptyState(
                icon: Icons.medication_outlined,
                title: 'No prescriptions yet',
                action: ElevatedButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Prescription'),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: _prescriptions.length,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PrescriptionCard(
                    prescription: _prescriptions[i],
                    onEdit: () => Navigator.of(context)
                        .push(MaterialPageRoute(
                          builder: (_) => AddEditPrescriptionScreen(
                            patientId: widget.patientId,
                            prescription: _prescriptions[i],
                          ),
                        ))
                        .then((_) => _load()),
                    onDelete: () => _delete(_prescriptions[i]),
                    onStatusChange: (s) => _changeStatus(_prescriptions[i], s),
                  ),
                ),
              ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            heroTag: 'rx_fab',
            onPressed: _add,
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(Prescription p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Prescription'),
        content:
            const Text('Are you sure you want to delete this prescription?'),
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
    if (confirm == true && p.id != null) {
      await safeApiCall(() => apiService.deletePrescription(p.id!));
      _load();
    }
  }

  Future<void> _changeStatus(Prescription p, String status) async {
    if (p.id == null) return;
    await safeApiCall(() => apiService.patchPrescriptionStatus(p.id!, status));
    _load();
  }
}

// ── Prescription Card ─────────────────────────────────────────────────────────

class _PrescriptionCard extends StatelessWidget {
  final Prescription prescription;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<String>? onStatusChange;

  const _PrescriptionCard({
    required this.prescription,
    this.onEdit,
    this.onDelete,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final p = prescription;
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.medication_outlined,
                    color: AppColors.info, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p.medicines.length} Medicine${p.medicines.length != 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      formatDate(p.prescribedDate),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (p.status != null) StatusBadge(status: p.status!),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz,
                    size: 18, color: AppColors.textHint),
                onSelected: (v) {
                  if (v == 'edit') onEdit?.call();
                  if (v == 'delete') onDelete?.call();
                  if (v == 'active') onStatusChange?.call('ACTIVE');
                  if (v == 'cancelled') onStatusChange?.call('CANCELLED');
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(
                      value: 'active', child: Text('Mark Active')),
                  const PopupMenuItem(
                      value: 'cancelled', child: Text('Cancel')),
                  const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete',
                          style: TextStyle(color: AppColors.error))),
                ],
              ),
            ],
          ),

          // Medicine list
          if (p.medicines.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            ...p.medicines.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.circle,
                          size: 6, color: AppColors.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          m.medicineName,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (m.dosage != null)
                        Text(m.dosage!,
                            style: Theme.of(context).textTheme.bodySmall),
                      if (m.frequency != null) ...[
                        const SizedBox(width: 8),
                        Text(m.frequency!,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: AppColors.textHint)),
                      ],
                    ],
                  ),
                )),
          ],

          if (p.instructions != null && p.instructions!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      p.instructions!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (p.doctorName != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 12, color: AppColors.textHint),
                const SizedBox(width: 4),
                Text('Dr. ${p.doctorName}',
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Add/Edit Prescription ─────────────────────────────────────────────────────

class AddEditPrescriptionScreen extends StatefulWidget {
  final int patientId;
  final Prescription? prescription;
  const AddEditPrescriptionScreen(
      {super.key, required this.patientId, this.prescription});

  @override
  State<AddEditPrescriptionScreen> createState() =>
      _AddEditPrescriptionScreenState();
}

class _AddEditPrescriptionScreenState extends State<AddEditPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _instructionsCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  List<_MedicineForm> _medicines = [_MedicineForm()];
  String _status = 'ACTIVE';
  bool _isLoading = false;
  String? _error;

  bool get _isEditing => widget.prescription != null;

  @override
  void initState() {
    super.initState();
    final p = widget.prescription;
    _instructionsCtrl.text = p?.instructions ?? '';
    _doctorCtrl.text = p?.doctorName ?? '';
    _dateCtrl.text =
        p?.prescribedDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    _status = p?.status ?? 'ACTIVE';
    if (p != null && p.medicines.isNotEmpty) {
      _medicines = p.medicines
          .map((m) => _MedicineForm(
                name: m.medicineName,
                dosage: m.dosage ?? '',
                frequency: m.frequency ?? '',
                duration: m.durationDays?.toString() ?? '',
              ))
          .toList();
    }
  }

  @override
  void dispose() {
    _instructionsCtrl.dispose();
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

    final medicines = _medicines
        .where((m) => m.nameCtrl.text.isNotEmpty)
        .map((m) => PrescriptionMedicine(
              medicineName: m.nameCtrl.text.trim(),
              dosage: m.dosageCtrl.text.trim().isEmpty
                  ? null
                  : m.dosageCtrl.text.trim(),
              frequency: m.freqCtrl.text.trim().isEmpty
                  ? null
                  : m.freqCtrl.text.trim(),
              durationDays: int.tryParse(m.durationCtrl.text.trim()),
            ))
        .toList();

    final prescription = Prescription(
      patientId: widget.patientId,
      prescribedDate: _dateCtrl.text.trim(),
      instructions: _instructionsCtrl.text.trim().isEmpty
          ? null
          : _instructionsCtrl.text.trim(),
      doctorName:
          _doctorCtrl.text.trim().isEmpty ? null : _doctorCtrl.text.trim(),
      status: _status,
      medicines: medicines,
    );

    try {
      if (_isEditing) {
        await apiService.updatePrescription(
            widget.prescription!.id!, prescription);
      } else {
        await apiService.createPrescription(prescription);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on DioException catch (e) {
      final err =
          e.error is ApiError ? e.error as ApiError : ApiError.fromDioError(e);
      setState(() => _error = err.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Prescription' : 'New Prescription'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: const Text('Save',
                style: TextStyle(
                    color: AppColors.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ErrorBanner(
                      message: _error!,
                      onDismiss: () => setState(() => _error = null)),
                ),
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.tryParse(_dateCtrl.text) ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (d != null)
                    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(d);
                },
                decoration: const InputDecoration(
                  labelText: 'Prescribed Date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _doctorCtrl,
                decoration: const InputDecoration(
                    labelText: 'Doctor Name',
                    prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _instructionsCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Instructions',
                    prefixIcon: Icon(Icons.notes_outlined)),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const ['ACTIVE', 'INACTIVE', 'CANCELLED']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? 'ACTIVE'),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text('Medicines',
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _medicines.add(_MedicineForm())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._medicines.asMap().entries.map((entry) {
                final idx = entry.key;
                final m = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('Medicine ${idx + 1}',
                              style: Theme.of(context).textTheme.labelLarge),
                          const Spacer(),
                          if (_medicines.length > 1)
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _medicines.removeAt(idx)),
                              child: const Icon(Icons.close,
                                  size: 18, color: AppColors.textHint),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: m.nameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Medicine Name *'),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: m.dosageCtrl,
                              decoration:
                                  const InputDecoration(labelText: 'Dosage'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: m.freqCtrl,
                              decoration:
                                  const InputDecoration(labelText: 'Frequency'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: m.durationCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(labelText: 'Days'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(_isEditing
                        ? 'Update Prescription'
                        : 'Add Prescription'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineForm {
  final TextEditingController nameCtrl;
  final TextEditingController dosageCtrl;
  final TextEditingController freqCtrl;
  final TextEditingController durationCtrl;

  _MedicineForm(
      {String name = '',
      String dosage = '',
      String frequency = '',
      String duration = ''})
      : nameCtrl = TextEditingController(text: name),
        dosageCtrl = TextEditingController(text: dosage),
        freqCtrl = TextEditingController(text: frequency),
        durationCtrl = TextEditingController(text: duration);
}
