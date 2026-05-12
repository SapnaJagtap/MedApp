// lib/features/doctor/presentation/screens/vitals_screen.dart

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_client.dart';
import '../../../patient/data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';

// ── Vitals Tab ────────────────────────────────────────────────────────────────

class VitalsTab extends StatefulWidget {
  final int patientId;
  const VitalsTab({super.key, required this.patientId});

  @override
  State<VitalsTab> createState() => _VitalsTabState();
}

class _VitalsTabState extends State<VitalsTab> {
  List<Vitals> _vitalsList = [];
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
        () => apiService.getVitalsByPatient(widget.patientId));
    if (mounted) {
      setState(() {
        _vitalsList = result.data ?? [];
        _error = result.error?.message;
        _isLoading = false;
      });
    }
  }

  void _addVitals() {
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => AddVitalsScreen(patientId: widget.patientId),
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
        _vitalsList.isEmpty
            ? EmptyState(
                icon: Icons.monitor_heart_outlined,
                title: 'No vitals recorded',
                action: ElevatedButton.icon(
                  onPressed: _addVitals,
                  icon: const Icon(Icons.add),
                  label: const Text('Record Vitals'),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: _vitalsList.length,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _VitalsCard(vitals: _vitalsList[i]),
                ),
              ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            heroTag: 'vitals_fab',
            onPressed: _addVitals,
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _VitalsCard extends StatelessWidget {
  final Vitals vitals;
  const _VitalsCard({required this.vitals});

  @override
  Widget build(BuildContext context) {
    final v = vitals;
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
              const Icon(Icons.monitor_heart_outlined,
                  size: 16, color: AppColors.accent),
              const SizedBox(width: 6),
              Text('Vitals Record',
                  style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              Text(formatDateTime(v.recordedAt),
                  style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (v.bloodPressureSystolic != null)
                _VitalChip(
                  icon: Icons.favorite_outline,
                  label: 'BP',
                  value:
                      '${v.bloodPressureSystolic!.toInt()}/${v.bloodPressureDiastolic?.toInt()} mmHg',
                  color: AppColors.error,
                ),
              if (v.heartRate != null)
                _VitalChip(
                  icon: Icons.monitor_heart_outlined,
                  label: 'HR',
                  value: '${v.heartRate!.toInt()} bpm',
                  color: AppColors.info,
                ),
              if (v.temperature != null)
                _VitalChip(
                  icon: Icons.thermostat_outlined,
                  label: 'Temp',
                  value: '${v.temperature!.toStringAsFixed(1)} °C',
                  color: AppColors.warning,
                ),
              if (v.oxygenSaturation != null)
                _VitalChip(
                  icon: Icons.air_outlined,
                  label: 'SpO₂',
                  value: '${v.oxygenSaturation!.toInt()}%',
                  color: AppColors.success,
                ),
              if (v.weight != null)
                _VitalChip(
                  icon: Icons.scale_outlined,
                  label: 'Weight',
                  value: '${v.weight} kg',
                  color: AppColors.primary,
                ),
              if (v.height != null)
                _VitalChip(
                  icon: Icons.height_outlined,
                  label: 'Height',
                  value: '${v.height} cm',
                  color: AppColors.primaryLight,
                ),
            ],
          ),
          if (v.notes != null && v.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(v.notes!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _VitalChip(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 10, color: color, fontWeight: FontWeight.w600)),
              Text(value,
                  style: TextStyle(
                      fontSize: 13, color: color, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Add Vitals Screen ─────────────────────────────────────────────────────────

class AddVitalsScreen extends StatefulWidget {
  final int patientId;
  final Vitals? vitals;
  const AddVitalsScreen({super.key, required this.patientId, this.vitals});

  @override
  State<AddVitalsScreen> createState() => _AddVitalsScreenState();
}

class _AddVitalsScreenState extends State<AddVitalsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bpSysCtrl = TextEditingController();
  final _bpDiaCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final v = widget.vitals;
    if (v != null) {
      _bpSysCtrl.text = v.bloodPressureSystolic?.toString() ?? '';
      _bpDiaCtrl.text = v.bloodPressureDiastolic?.toString() ?? '';
      _heartRateCtrl.text = v.heartRate?.toString() ?? '';
      _tempCtrl.text = v.temperature?.toString() ?? '';
      _spo2Ctrl.text = v.oxygenSaturation?.toString() ?? '';
      _weightCtrl.text = v.weight?.toString() ?? '';
      _heightCtrl.text = v.height?.toString() ?? '';
      _notesCtrl.text = v.notes ?? '';
    }
  }

  @override
  void dispose() {
    _bpSysCtrl.dispose();
    _bpDiaCtrl.dispose();
    _heartRateCtrl.dispose();
    _tempCtrl.dispose();
    _spo2Ctrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final vitals = Vitals(
      patientId: widget.patientId,
      bloodPressureSystolic: double.tryParse(_bpSysCtrl.text),
      bloodPressureDiastolic: double.tryParse(_bpDiaCtrl.text),
      heartRate: double.tryParse(_heartRateCtrl.text),
      temperature: double.tryParse(_tempCtrl.text),
      oxygenSaturation: double.tryParse(_spo2Ctrl.text),
      weight: double.tryParse(_weightCtrl.text),
      height: double.tryParse(_heightCtrl.text),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      recordedAt: DateTime.now().toIso8601String(),
    );

    try {
      if (widget.vitals?.id != null) {
        await apiService.updateVitals(widget.vitals!.id!, vitals);
      } else {
        await apiService.createVitals(vitals);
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

  Widget _numField(TextEditingController ctrl, String label, {String? suffix}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vitals != null ? 'Edit Vitals' : 'Record Vitals'),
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
              Text('Cardiovascular',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _numField(_bpSysCtrl, 'Systolic', suffix: 'mmHg')),
                  const SizedBox(width: 12),
                  Expanded(
                      child:
                          _numField(_bpDiaCtrl, 'Diastolic', suffix: 'mmHg')),
                ],
              ),
              const SizedBox(height: 14),
              _numField(_heartRateCtrl, 'Heart Rate', suffix: 'bpm'),
              const SizedBox(height: 24),
              Text('Respiratory & Temperature',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _numField(_tempCtrl, 'Temperature', suffix: '°C')),
                  const SizedBox(width: 12),
                  Expanded(child: _numField(_spo2Ctrl, 'SpO₂', suffix: '%')),
                ],
              ),
              const SizedBox(height: 24),
              Text('Body Measurements',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _numField(_weightCtrl, 'Weight', suffix: 'kg')),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _numField(_heightCtrl, 'Height', suffix: 'cm')),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Notes', prefixIcon: Icon(Icons.notes_outlined)),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Save Vitals'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
