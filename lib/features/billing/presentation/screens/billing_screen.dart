// lib/features/billing/presentation/screens/billing_screen.dart

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_client.dart';
import '../../../patient/data/models/patient_models.dart';
import '../../../shared/presentation/widgets/app_widgets.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});
  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Billing', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateInvoiceScreen())),
            tooltip: 'New Invoice',
          ),
        ],
      ),
      body: const _InvoiceListTab(),
    );
  }
}

class _InvoiceListTab extends StatefulWidget {
  const _InvoiceListTab();
  @override
  State<_InvoiceListTab> createState() => _InvoiceListTabState();
}

class _InvoiceListTabState extends State<_InvoiceListTab> {
  // Since there's no general GET /billing/invoices endpoint, we use patient search
  final _searchCtrl = TextEditingController();
  List<Patient> _patients = [];
  bool _isSearching = false;
  bool _hasSearched = false;

  Future<void> _search() async {
    if (_searchCtrl.text.trim().isEmpty) return;
    setState(() => _isSearching = true);
    final result = await safeApiCall(
      () => apiService.billingPatientSearch(_searchCtrl.text.trim()),
    );
    if (mounted) {
      setState(() {
        _patients = result.data ?? [];
        _isSearching = false;
        _hasSearched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Search patient for billing...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _isSearching ? null : _search,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(56, 52),
                  padding: EdgeInsets.zero,
                ),
                child: _isSearching
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.search),
              ),
            ],
          ),
        ),
        Expanded(
          child: !_hasSearched
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Search for a patient',
                  subtitle: 'Enter patient name or ID to view billing records',
                )
              : _patients.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off, title: 'No patients found')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: _patients.length,
                      itemBuilder: (ctx, i) {
                        final p = _patients[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _BillingPatientCard(
                            patient: p,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      PatientInvoicesScreen(patient: p)),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _BillingPatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;
  const _BillingPatientCard({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
                patient.firstName.isNotEmpty
                    ? patient.firstName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(patient.fullName,
                      style: Theme.of(context).textTheme.titleSmall),
                  if (patient.phone != null)
                    Text(patient.phone!,
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.receipt_long_outlined, color: AppColors.accent),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

// ── Patient Invoices ──────────────────────────────────────────────────────────

class PatientInvoicesScreen extends StatefulWidget {
  final Patient patient;
  const PatientInvoicesScreen({super.key, required this.patient});
  @override
  State<PatientInvoicesScreen> createState() => _PatientInvoicesScreenState();
}

class _PatientInvoicesScreenState extends State<PatientInvoicesScreen> {
  // NOTE: there's no list-by-patient invoices endpoint, so we show an option to create
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Invoices — ${widget.patient.fullName}')),
      body: EmptyState(
        icon: Icons.receipt_outlined,
        title: 'No invoices yet',
        subtitle: 'Create a new invoice for this patient',
        action: ElevatedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CreateInvoiceScreen(patient: widget.patient)),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Create Invoice'),
        ),
      ),
    );
  }
}

// ── Create Invoice ────────────────────────────────────────────────────────────

class CreateInvoiceScreen extends StatefulWidget {
  final Patient? patient;
  const CreateInvoiceScreen({super.key, this.patient});
  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientSearchCtrl = TextEditingController();
  final _dueDateCtrl = TextEditingController();

  Patient? _selectedPatient;
  InsuranceProvider? _selectedInsurance;
  List<InsuranceProvider> _insuranceProviders = [];
  List<_ItemForm> _items = [_ItemForm()];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  Invoice? _createdInvoice;

  @override
  void initState() {
    super.initState();
    _selectedPatient = widget.patient;
    if (_selectedPatient != null)
      _patientSearchCtrl.text = _selectedPatient!.fullName;
    _loadInsuranceProviders();
  }

  Future<void> _loadInsuranceProviders() async {
    final result = await safeApiCall(() => apiService.getInsuranceProviders());
    if (mounted && result.data != null) {
      setState(() => _insuranceProviders = result.data!);
    }
  }

  Future<void> _searchPatient(String q) async {
    if (q.trim().isEmpty) return;
    setState(() => _isLoading = true);
    final result =
        await safeApiCall(() => apiService.billingPatientSearch(q.trim()));
    if (mounted) {
      setState(() => _isLoading = false);
      if (result.data != null && result.data!.isNotEmpty) {
        _showPatientPicker(result.data!);
      }
    }
  }

  void _showPatientPicker(List<Patient> patients) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: patients.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(patients[i].fullName),
          subtitle: Text(patients[i].phone ?? ''),
          onTap: () {
            setState(() {
              _selectedPatient = patients[i];
              _patientSearchCtrl.text = patients[i].fullName;
            });
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  double get _total => _items.fold(0, (sum, item) {
        final qty = int.tryParse(item.qtyCtrl.text) ?? 1;
        final price = double.tryParse(item.priceCtrl.text) ?? 0;
        return sum + (qty * price);
      });

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatient?.id == null) {
      setState(() => _error = 'Please select a patient');
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final invoice = await apiService.createInvoice(Invoice(
        patientId: _selectedPatient!.id,
        patientName: _selectedPatient!.fullName,
        status: 'DRAFT',
        insuranceProvider: _selectedInsurance?.name,
        dueDate:
            _dueDateCtrl.text.trim().isEmpty ? null : _dueDateCtrl.text.trim(),
      ));

      // Add items
      for (final item in _items) {
        if (item.descCtrl.text.trim().isEmpty) continue;
        await safeApiCall(() => apiService.addInvoiceItem(
            invoice.id!,
            InvoiceItem(
              description: item.descCtrl.text.trim(),
              unitPrice: double.tryParse(item.priceCtrl.text),
              quantity: int.tryParse(item.qtyCtrl.text) ?? 1,
            )));
      }

      setState(() {
        _createdInvoice = invoice;
        _isSaving = false;
      });
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => InvoiceDetailScreen(invoiceId: invoice.id!),
        ));
      }
    } on DioException catch (e) {
      final err =
          e.error is ApiError ? e.error as ApiError : ApiError.fromDioError(e);
      setState(() {
        _error = err.message;
        _isSaving = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Invoice'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: const Text('Create',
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

              Text('Patient',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _patientSearchCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Search patient...',
                        prefixIcon: Icon(Icons.person_search_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _searchPatient(_patientSearchCtrl.text),
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        padding: EdgeInsets.zero),
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.search),
                  ),
                ],
              ),
              if (_selectedPatient != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: AppColors.accent.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.accent, size: 16),
                      const SizedBox(width: 8),
                      Text(_selectedPatient!.fullName,
                          style: const TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              if (_insuranceProviders.isNotEmpty) ...[
                DropdownButtonFormField<InsuranceProvider?>(
                  value: _selectedInsurance,
                  decoration: const InputDecoration(
                    labelText: 'Insurance Provider (optional)',
                  ),
                  items: [
                    const DropdownMenuItem<InsuranceProvider?>(
                      value: null,
                      child: Text('No insurance'),
                    ),
                    ..._insuranceProviders.map(
                      (p) => DropdownMenuItem<InsuranceProvider?>(
                        value: p,
                        child: Text(p.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedInsurance = v),
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _dueDateCtrl,
                readOnly: true,
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (d != null)
                    _dueDateCtrl.text = d.toIso8601String().split('T').first;
                },
                decoration: const InputDecoration(
                  labelText: 'Due Date (optional)',
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                ),
              ),

              const SizedBox(height: 24),
              Row(
                children: [
                  Text('Line Items',
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => setState(() => _items.add(_ItemForm())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Item'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              ..._items.asMap().entries.map((e) {
                final idx = e.key;
                final item = e.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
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
                          Text('Item ${idx + 1}',
                              style: Theme.of(context).textTheme.labelLarge),
                          const Spacer(),
                          if (_items.length > 1)
                            GestureDetector(
                              onTap: () => setState(() => _items.removeAt(idx)),
                              child: const Icon(Icons.close,
                                  size: 18, color: AppColors.textHint),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: item.descCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                        validator: (v) => idx == 0 && (v == null || v.isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: item.priceCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                  labelText: 'Unit Price', prefixText: '₹ '),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: item.qtyCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(labelText: 'Qty'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

              // Total
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppColors.primary.withOpacity(0.15)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Amount',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      '₹ ${_total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Create Invoice'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemForm {
  final descCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
}

// ── Invoice Detail ────────────────────────────────────────────────────────────

class InvoiceDetailScreen extends StatefulWidget {
  final int invoiceId;
  const InvoiceDetailScreen({super.key, required this.invoiceId});
  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  Invoice? _invoice;
  bool _isLoading = true;
  String? _error;
  bool _actionLoading = false;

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
    final result =
        await safeApiCall(() => apiService.getInvoice(widget.invoiceId));
    if (mounted) {
      setState(() {
        _invoice = result.data;
        _error = result.error?.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _sendInvoice() async {
    setState(() => _actionLoading = true);
    await safeApiCall(() => apiService.sendInvoice(widget.invoiceId));
    if (mounted) {
      setState(() => _actionLoading = false);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: AppColors.accent)));
    if (_error != null)
      return Scaffold(
        appBar: AppBar(),
        body: Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        )),
      );

    final inv = _invoice!;
    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice #${inv.id}'),
        actions: [
          if (inv.status == 'DRAFT')
            TextButton(
              onPressed: _actionLoading ? null : _sendInvoice,
              child:
                  const Text('Send', style: TextStyle(color: AppColors.accent)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_outlined,
                          color: Colors.white60, size: 20),
                      const SizedBox(width: 8),
                      Text('INVOICE #${inv.id}',
                          style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                              letterSpacing: 1)),
                      const Spacer(),
                      if (inv.status != null) StatusBadge(status: inv.status!),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    inv.patientName ?? 'Unknown Patient',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800),
                  ),
                  if (inv.insuranceProvider != null)
                    Text('Insurance: ${inv.insuranceProvider}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Amount',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                          Text(
                            '₹ ${inv.totalAmount?.toStringAsFixed(2) ?? '0.00'}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      if (inv.dueDate != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Due Date',
                                style: TextStyle(
                                    color: Colors.white60, fontSize: 12)),
                            Text(formatDate(inv.dueDate),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Line items
            Text('Line Items', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (inv.items.isEmpty)
              const EmptyState(icon: Icons.list_alt_outlined, title: 'No items')
            else
              ...inv.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.description ?? 'Item',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.w500)),
                                Text('Qty: ${item.quantity ?? 1}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                  '₹ ${item.unitPrice?.toStringAsFixed(2) ?? '0.00'}',
                                  style: Theme.of(context).textTheme.bodySmall),
                              Text(
                                '₹ ${item.totalPrice?.toStringAsFixed(2) ?? '0.00'}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),

            const SizedBox(height: 20),
            if (inv.status == 'DRAFT')
              OutlinedButton.icon(
                onPressed: _actionLoading ? null : _sendInvoice,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Send Invoice'),
              ),
          ],
        ),
      ),
    );
  }
}
