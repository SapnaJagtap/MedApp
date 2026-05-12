// lib/features/nurse/presentation/screens/nurse_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_client.dart';
import '../../../patient/data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';

class NurseDashboardScreen extends StatefulWidget {
  const NurseDashboardScreen({super.key});
  @override
  State<NurseDashboardScreen> createState() => _NurseDashboardScreenState();
}

class _NurseDashboardScreenState extends State<NurseDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Nurse Station', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Ward'),
            Tab(text: 'Queue'),
            Tab(text: 'Tasks'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          WardPatientsTab(),
          QueueTab(),
          TasksTab(),
        ],
      ),
    );
  }
}

// ── Ward Patients ─────────────────────────────────────────────────────────────

class WardPatientsTab extends StatefulWidget {
  const WardPatientsTab({super.key});
  @override
  State<WardPatientsTab> createState() => _WardPatientsTabState();
}

class _WardPatientsTabState extends State<WardPatientsTab> {
  List<Patient> _patients = [];
  bool _isLoading = true;
  String? _error;
  String? _priorityFilter;
  final _wardCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await safeApiCall(() => apiService.getNurseWardPatients(
      wardId: _wardCtrl.text.trim().isEmpty ? null : _wardCtrl.text.trim(),
      priority: _priorityFilter,
    ));
    if (mounted) {
      setState(() {
        _patients = result.data ?? [];
        _error = result.error?.message;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _wardCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Filter by Ward ID',
                    prefixIcon: Icon(Icons.bed_outlined, size: 18),
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              const SizedBox(width: 10),
              PopupMenuButton<String?>(
                icon: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _priorityFilter != null ? AppColors.primary : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Icon(Icons.filter_list, size: 18,
                    color: _priorityFilter != null ? Colors.white : AppColors.textSecondary),
                ),
                onSelected: (v) { setState(() => _priorityFilter = v); _load(); },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: null, child: Text('All Priorities')),
                  const PopupMenuItem(value: 'HIGH', child: Text('High')),
                  const PopupMenuItem(value: 'MEDIUM', child: Text('Medium')),
                  const PopupMenuItem(value: 'LOW', child: Text('Low')),
                  const PopupMenuItem(value: 'NORMAL', child: Text('Normal')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
              : _error != null
                  ? Center(child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ))
                  : _patients.isEmpty
                      ? const EmptyState(icon: Icons.bed_outlined, title: 'No ward patients', subtitle: 'No patients found for this ward/priority')
                      : RefreshIndicator(
                          onRefresh: _load,
                          color: AppColors.accent,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: _patients.length,
                            itemBuilder: (ctx, i) {
                              final p = _patients[i];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _WardPatientCard(patient: p, onNote: () => _addNote(p)),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  void _addNote(Patient p) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Note — ${p.fullName}', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 4,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Write a note...'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (ctrl.text.trim().isEmpty) return;
                  await safeApiCall(() => apiService.addNurseNote({
                    'patientId': p.id,
                    'note': ctrl.text.trim(),
                    'timestamp': DateTime.now().toIso8601String(),
                  }));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WardPatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onNote;
  const _WardPatientCard({required this.patient, required this.onNote});

  @override
  Widget build(BuildContext context) {
    final p = patient;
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
            backgroundColor: AppColors.primary.withOpacity(0.08),
            child: Text(
              p.firstName.isNotEmpty ? p.firstName[0].toUpperCase() : '?',
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.fullName, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (p.wardId != null) ...[
                      const Icon(Icons.bed_outlined, size: 12, color: AppColors.textHint),
                      const SizedBox(width: 3),
                      Text(p.wardId!, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: 8),
                    ],
                    if (p.priority != null) PriorityBadge(priority: p.priority!),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.note_add_outlined, color: AppColors.accent, size: 20),
            onPressed: onNote,
            tooltip: 'Add Note',
          ),
        ],
      ),
    );
  }
}

// ── Queue Tab ─────────────────────────────────────────────────────────────────

class QueueTab extends StatefulWidget {
  const QueueTab({super.key});
  @override
  State<QueueTab> createState() => _QueueTabState();
}

class _QueueTabState extends State<QueueTab> {
  List<QueueEntry> _queue = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await safeApiCall(() => apiService.getQueue());
    if (mounted) {
      setState(() {
        _queue = result.data ?? [];
        _error = result.error?.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(QueueEntry entry, String status) async {
    if (entry.id == null) return;
    await safeApiCall(() => apiService.updateQueueEntry(entry.id!, {'status': status}));
    _load();
  }

  Future<void> _deleteEntry(QueueEntry entry) async {
    if (entry.id == null) return;
    await safeApiCall(() => apiService.deleteQueueEntry(entry.id!));
    _load();
  }

  void _addToQueue() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddQueueSheet(onAdded: _load),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? Center(child: Text(_error!))
              : _queue.isEmpty
                  ? EmptyState(
                      icon: Icons.queue_outlined,
                      title: 'Queue is empty',
                      action: ElevatedButton.icon(
                        onPressed: _addToQueue,
                        icon: const Icon(Icons.add),
                        label: const Text('Add to Queue'),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.accent,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: _queue.length,
                        itemBuilder: (ctx, i) {
                          final q = _queue[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _QueueCard(
                              entry: q,
                              onStatusChange: (s) => _updateStatus(q, s),
                              onDelete: () => _deleteEntry(q),
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'queue_fab',
        onPressed: _addToQueue,
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add to Queue', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  final QueueEntry entry;
  final ValueChanged<String> onStatusChange;
  final VoidCallback onDelete;

  const _QueueCard({required this.entry, required this.onStatusChange, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final q = entry;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${q.position ?? '—'}',
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(q.patientName ?? 'Unknown', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (q.priority != null) PriorityBadge(priority: q.priority!),
                    const SizedBox(width: 8),
                    if (q.reason != null)
                      Expanded(child: Text(q.reason!, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ],
            ),
          ),
          if (q.status != null) StatusBadge(status: q.status!),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textHint),
            onSelected: (v) {
              if (v == 'serving') onStatusChange('SERVING');
              if (v == 'done') onStatusChange('DONE');
              if (v == 'delete') onDelete();
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'serving', child: Text('Mark Serving')),
              const PopupMenuItem(value: 'done', child: Text('Mark Done')),
              const PopupMenuItem(value: 'delete', child: Text('Remove', style: TextStyle(color: AppColors.error))),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddQueueSheet extends StatefulWidget {
  final VoidCallback onAdded;
  const _AddQueueSheet({required this.onAdded});

  @override
  State<_AddQueueSheet> createState() => _AddQueueSheetState();
}

class _AddQueueSheetState extends State<_AddQueueSheet> {
  final _patientNameCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String _priority = 'NORMAL';
  bool _isLoading = false;

  @override
  void dispose() {
    _patientNameCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add to Queue', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _patientNameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Patient Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonCtrl,
              decoration: const InputDecoration(labelText: 'Reason'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: const ['NORMAL', 'LOW', 'MEDIUM', 'HIGH']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => _priority = v ?? 'NORMAL'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : () async {
                if (_patientNameCtrl.text.trim().isEmpty) return;
                setState(() => _isLoading = true);
                await safeApiCall(() => apiService.addToQueue(QueueEntry(
                  patientName: _patientNameCtrl.text.trim(),
                  reason: _reasonCtrl.text.trim().isEmpty ? null : _reasonCtrl.text.trim(),
                  priority: _priority,
                  status: 'WAITING',
                )));
                if (mounted) { widget.onAdded(); Navigator.pop(context); }
              },
              child: _isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Add to Queue'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tasks Tab ─────────────────────────────────────────────────────────────────

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});
  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  List<NurseTask> _tasks = [];
  bool _isLoading = true;
  String? _error;
  String _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await safeApiCall(() => apiService.getTasks(shiftDate: _selectedDate));
    if (mounted) {
      setState(() {
        _tasks = result.data ?? [];
        _error = result.error?.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleComplete(NurseTask task) async {
    if (task.id == null) return;
    final newStatus = task.status == 'DONE' ? 'PENDING' : 'DONE';
    await safeApiCall(() => apiService.patchTask(task.id!, {'status': newStatus}));
    _load();
  }

  void _addTask() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddTaskSheet(shiftDate: _selectedDate, onAdded: _load),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: GestureDetector(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.tryParse(_selectedDate) ?? DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) {
                  setState(() => _selectedDate = DateFormat('yyyy-MM-dd').format(d));
                  _load();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy').format(DateTime.parse(_selectedDate)),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    const Icon(Icons.keyboard_arrow_down, color: AppColors.textHint),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                : _error != null
                    ? Center(child: Text(_error!))
                    : _tasks.isEmpty
                        ? EmptyState(
                            icon: Icons.task_outlined,
                            title: 'No tasks for this shift',
                            action: ElevatedButton.icon(
                              onPressed: _addTask,
                              icon: const Icon(Icons.add),
                              label: const Text('Add Task'),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            color: AppColors.accent,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                              itemCount: _tasks.length,
                              itemBuilder: (ctx, i) {
                                final t = _tasks[i];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _TaskCard(task: t, onToggle: () => _toggleComplete(t)),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'task_fab',
        onPressed: _addTask,
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Task', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final NurseTask task;
  final VoidCallback onToggle;
  const _TaskCard({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final done = task.status == 'DONE';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: done ? AppColors.surfaceVariant : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: done ? AppColors.divider : AppColors.divider),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: done ? AppColors.success : Colors.transparent,
                border: Border.all(color: done ? AppColors.success : AppColors.textHint, width: 2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: done
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.description ?? 'Task',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: done ? AppColors.textHint : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (task.assignedTo != null)
                  Text(task.assignedTo!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (task.priority != null) PriorityBadge(priority: task.priority!),
        ],
      ),
    );
  }
}

class _AddTaskSheet extends StatefulWidget {
  final String shiftDate;
  final VoidCallback onAdded;
  const _AddTaskSheet({required this.shiftDate, required this.onAdded});

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _descCtrl = TextEditingController();
  final _assignedCtrl = TextEditingController();
  final _wardCtrl = TextEditingController();
  String _priority = 'NORMAL';
  bool _isLoading = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    _assignedCtrl.dispose();
    _wardCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Task', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _descCtrl,
              autofocus: true,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Task description *'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _assignedCtrl,
                    decoration: const InputDecoration(labelText: 'Assigned to'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _wardCtrl,
                    decoration: const InputDecoration(labelText: 'Ward ID'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: const ['NORMAL', 'LOW', 'MEDIUM', 'HIGH']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => _priority = v ?? 'NORMAL'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : () async {
                if (_descCtrl.text.trim().isEmpty) return;
                setState(() => _isLoading = true);
                await safeApiCall(() => apiService.createTask(NurseTask(
                  description: _descCtrl.text.trim(),
                  assignedTo: _assignedCtrl.text.trim().isEmpty ? null : _assignedCtrl.text.trim(),
                  wardId: _wardCtrl.text.trim().isEmpty ? null : _wardCtrl.text.trim(),
                  priority: _priority,
                  shiftDate: widget.shiftDate,
                  status: 'PENDING',
                )));
                if (mounted) { widget.onAdded(); Navigator.pop(context); }
              },
              child: _isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }
}
