// lib/core/api/api_service.dart

import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import 'api_client.dart';
import '../../features/auth/data/models/auth_models.dart';
import '../../features/patient/data/models/patient_models.dart';

class ApiService {
  final Dio _dio = ApiClient.instance;

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<AuthResponse> login(LoginRequest request) async {
    final res = await _dio.post(ApiEndpoints.login, data: request.toJson());
    return AuthResponse.fromJson(res.data);
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    final res = await _dio.post(ApiEndpoints.register, data: request.toJson());
    return AuthResponse.fromJson(res.data);
  }

  Future<UserProfile> getMe() async {
    final res = await _dio.get(ApiEndpoints.me);
    return UserProfile.fromJson(res.data);
  }

  Future<bool> checkEmail(String email) async {
    final res = await _dio.get(ApiEndpoints.checkEmail, queryParameters: {'email': email});
    return res.data['available'] ?? !(res.data['exists'] ?? false);
  }

  Future<bool> checkUsername(String username) async {
    final res = await _dio.get(ApiEndpoints.checkUsername, queryParameters: {'username': username});
    return res.data['available'] ?? !(res.data['exists'] ?? false);
  }

  Future<void> forgotPassword(String email) async {
    await _dio.post(ApiEndpoints.forgotPassword, data: {'email': email});
  }

  Future<void> resetPassword({required String token, required String password}) async {
    await _dio.post(ApiEndpoints.resetPassword, data: {'token': token, 'password': password});
  }

  // ── Doctor Dashboard ──────────────────────────────────────────────────────

  Future<DoctorDashboard> getDoctorDashboard() async {
    final res = await _dio.get(ApiEndpoints.doctorDashboard);
    return DoctorDashboard.fromJson(res.data);
  }

  // ── Patients ──────────────────────────────────────────────────────────────

  Future<List<Patient>> getPatients({
    String? search,
    String? status,
    int page = 0,
    int limit = 20,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.patients,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null) 'status': status,
        'page': page,
        'limit': limit,
      },
    );
    final data = res.data;
    if (data is List) return data.map((p) => Patient.fromJson(p)).toList();
    if (data is Map && data['content'] is List) {
      return (data['content'] as List).map((p) => Patient.fromJson(p)).toList();
    }
    return [];
  }

  Future<List<Patient>> searchPatients(String query) async {
    final res = await _dio.get(ApiEndpoints.patientSearch, queryParameters: {'query': query});
    final data = res.data;
    if (data is List) return data.map((p) => Patient.fromJson(p)).toList();
    return [];
  }

  Future<Patient> getPatient(int id) async {
    final res = await _dio.get('${ApiEndpoints.patients}/$id');
    return Patient.fromJson(res.data);
  }

  Future<Patient> createPatient(Patient patient) async {
    final res = await _dio.post(ApiEndpoints.patients, data: patient.toJson());
    return Patient.fromJson(res.data);
  }

  Future<Patient> updatePatient(int id, Patient patient) async {
    final res = await _dio.put('${ApiEndpoints.patients}/$id', data: patient.toJson());
    return Patient.fromJson(res.data);
  }

  Future<Patient> patchPatient(int id, Map<String, dynamic> data) async {
    final res = await _dio.patch('${ApiEndpoints.patients}/$id', data: data);
    return Patient.fromJson(res.data);
  }

  Future<void> deletePatient(int id) async {
    await _dio.delete('${ApiEndpoints.patients}/$id');
  }

  Future<dynamic> getPatientHistory(int id) async {
    final res = await _dio.get('${ApiEndpoints.patients}/$id/history');
    return res.data;
  }

  Future<Vitals?> getPatientCurrentVitals(int id) async {
    final res = await _dio.get('${ApiEndpoints.patients}/$id/vitals/current');
    if (res.data == null) return null;
    return Vitals.fromJson(res.data);
  }

  Future<List<Diagnosis>> getPatientDiagnoses(int id) async {
    final res = await _dio.get('${ApiEndpoints.patients}/$id/diagnoses');
    final data = res.data;
    if (data is List) return data.map((d) => Diagnosis.fromJson(d)).toList();
    return [];
  }

  Future<List<Prescription>> getPatientPrescriptions(int id) async {
    final res = await _dio.get('${ApiEndpoints.patients}/$id/prescriptions');
    final data = res.data;
    if (data is List) return data.map((p) => Prescription.fromJson(p)).toList();
    return [];
  }

  // ── Diagnoses ─────────────────────────────────────────────────────────────

  Future<Diagnosis> createDiagnosis(Diagnosis diagnosis) async {
    final res = await _dio.post(ApiEndpoints.diagnoses, data: diagnosis.toJson());
    return Diagnosis.fromJson(res.data);
  }

  Future<List<Diagnosis>> getDiagnosesByPatient(int patientId) async {
    final res = await _dio.get('${ApiEndpoints.diagnoses}/patient/$patientId');
    final data = res.data;
    if (data is List) return data.map((d) => Diagnosis.fromJson(d)).toList();
    return [];
  }

  Future<List<Diagnosis>> getDiagnoses({
    int? patientId,
    String? priority,
    String? status,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.diagnoses,
      queryParameters: {
        if (patientId != null) 'patientId': patientId,
        if (priority != null) 'priority': priority,
        if (status != null) 'status': status,
      },
    );
    final data = res.data;
    if (data is List) return data.map((d) => Diagnosis.fromJson(d)).toList();
    return [];
  }

  Future<Diagnosis> updateDiagnosis(int id, Diagnosis diagnosis) async {
    final res = await _dio.put('${ApiEndpoints.diagnoses}/$id', data: diagnosis.toJson());
    return Diagnosis.fromJson(res.data);
  }

  Future<Diagnosis> patchDiagnosisStatus(int id, String status) async {
    final res = await _dio.patch(
      '${ApiEndpoints.diagnoses}/$id/status',
      data: {'status': status},
    );
    return Diagnosis.fromJson(res.data);
  }

  Future<void> deleteDiagnosis(int id) async {
    await _dio.delete('${ApiEndpoints.diagnoses}/$id');
  }

  // ── Prescriptions ─────────────────────────────────────────────────────────

  Future<Prescription> createPrescription(Prescription prescription) async {
    final res = await _dio.post(ApiEndpoints.prescriptions, data: prescription.toJson());
    return Prescription.fromJson(res.data);
  }

  Future<Prescription> getPrescription(int id) async {
    final res = await _dio.get('${ApiEndpoints.prescriptions}/$id');
    return Prescription.fromJson(res.data);
  }

  Future<List<Prescription>> getPrescriptionsByPatient(int patientId) async {
    final res = await _dio.get('${ApiEndpoints.prescriptions}/patient/$patientId');
    final data = res.data;
    if (data is List) return data.map((p) => Prescription.fromJson(p)).toList();
    return [];
  }

  Future<List<Prescription>> getPrescriptions({int? patientId, String? status}) async {
    final res = await _dio.get(
      ApiEndpoints.prescriptions,
      queryParameters: {
        if (patientId != null) 'patientId': patientId,
        if (status != null) 'status': status,
      },
    );
    final data = res.data;
    if (data is List) return data.map((p) => Prescription.fromJson(p)).toList();
    return [];
  }

  Future<Prescription> updatePrescription(int id, Prescription prescription) async {
    final res = await _dio.put('${ApiEndpoints.prescriptions}/$id', data: prescription.toJson());
    return Prescription.fromJson(res.data);
  }

  Future<Prescription> patchPrescriptionStatus(int id, String status) async {
    final res = await _dio.patch(
      '${ApiEndpoints.prescriptions}/$id/status',
      data: {'status': status},
    );
    return Prescription.fromJson(res.data);
  }

  Future<void> deletePrescription(int id) async {
    await _dio.delete('${ApiEndpoints.prescriptions}/$id');
  }

  Future<Response> getPrescriptionPdf(int id) async {
    return _dio.get(
      '${ApiEndpoints.prescriptions}/$id/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
  }

  // ── Vitals ────────────────────────────────────────────────────────────────

  Future<Vitals> createVitals(Vitals vitals) async {
    final res = await _dio.post(ApiEndpoints.vitals, data: vitals.toJson());
    return Vitals.fromJson(res.data);
  }

  Future<List<Vitals>> getVitalsByPatient(int patientId) async {
    final res = await _dio.get('${ApiEndpoints.vitals}/patient/$patientId');
    final data = res.data;
    if (data is List) return data.map((v) => Vitals.fromJson(v)).toList();
    return [];
  }

  Future<Vitals> updateVitals(int id, Vitals vitals) async {
    final res = await _dio.put('${ApiEndpoints.vitals}/$id', data: vitals.toJson());
    return Vitals.fromJson(res.data);
  }

  // ── Queue ─────────────────────────────────────────────────────────────────

  Future<List<QueueEntry>> getQueue() async {
    final res = await _dio.get(ApiEndpoints.queue);
    final data = res.data;
    if (data is List) return data.map((q) => QueueEntry.fromJson(q)).toList();
    return [];
  }

  Future<QueueEntry> addToQueue(QueueEntry entry) async {
    final res = await _dio.post(ApiEndpoints.queue, data: entry.toJson());
    return QueueEntry.fromJson(res.data);
  }

  Future<QueueEntry> updateQueueEntry(int id, Map<String, dynamic> data) async {
    final res = await _dio.put('${ApiEndpoints.queue}/$id', data: data);
    return QueueEntry.fromJson(res.data);
  }

  Future<void> deleteQueueEntry(int id) async {
    await _dio.delete('${ApiEndpoints.queue}/$id');
  }

  // ── Tasks ─────────────────────────────────────────────────────────────────

  Future<List<NurseTask>> getTasks({String? wardId, String? shiftDate}) async {
    final res = await _dio.get(
      ApiEndpoints.tasks,
      queryParameters: {
        if (wardId != null) 'wardId': wardId,
        if (shiftDate != null) 'shiftDate': shiftDate,
      },
    );
    final data = res.data;
    if (data is List) return data.map((t) => NurseTask.fromJson(t)).toList();
    return [];
  }

  Future<NurseTask> createTask(NurseTask task) async {
    final res = await _dio.post(ApiEndpoints.tasks, data: task.toJson());
    return NurseTask.fromJson(res.data);
  }

  Future<NurseTask> patchTask(int id, Map<String, dynamic> data) async {
    final res = await _dio.patch('${ApiEndpoints.tasks}/$id', data: data);
    return NurseTask.fromJson(res.data);
  }

  // ── Nurse ─────────────────────────────────────────────────────────────────

  Future<dynamic> getNurseDashboard() async {
    final res = await _dio.get(ApiEndpoints.nurseDashboard);
    return res.data;
  }

  Future<List<Patient>> getNurseWardPatients({String? wardId, String? priority}) async {
    final res = await _dio.get(
      ApiEndpoints.nurseWardPatients,
      queryParameters: {
        if (wardId != null) 'wardId': wardId,
        if (priority != null) 'priority': priority,
      },
    );
    final data = res.data;
    if (data is List) return data.map((p) => Patient.fromJson(p)).toList();
    return [];
  }

  Future<void> addNurseNote(Map<String, dynamic> note) async {
    await _dio.post(ApiEndpoints.nurseNotes, data: note);
  }

  // ── Billing ───────────────────────────────────────────────────────────────

  Future<List<Patient>> billingPatientSearch(String query) async {
    final res = await _dio.get(ApiEndpoints.billingPatientSearch, queryParameters: {'q': query});
    final data = res.data;
    if (data is List) return data.map((p) => Patient.fromJson(p)).toList();
    return [];
  }

  Future<List<InsuranceProvider>> getInsuranceProviders() async {
    final res = await _dio.get(ApiEndpoints.insuranceProviders);
    final data = res.data;
    if (data is List) return data.map((i) => InsuranceProvider.fromJson(i)).toList();
    return [];
  }

  Future<Invoice> createInvoice(Invoice invoice) async {
    final res = await _dio.post(ApiEndpoints.billingInvoices, data: invoice.toJson());
    return Invoice.fromJson(res.data);
  }

  Future<Invoice> getInvoice(int id) async {
    final res = await _dio.get('${ApiEndpoints.billingInvoices}/$id');
    return Invoice.fromJson(res.data);
  }

  Future<Invoice> updateInvoice(int id, Invoice invoice) async {
    final res = await _dio.put('${ApiEndpoints.billingInvoices}/$id', data: invoice.toJson());
    return Invoice.fromJson(res.data);
  }

  Future<InvoiceItem> addInvoiceItem(int invoiceId, InvoiceItem item) async {
    final res = await _dio.post('${ApiEndpoints.billingInvoices}/$invoiceId/items', data: item.toJson());
    return InvoiceItem.fromJson(res.data);
  }

  Future<InvoiceItem> updateInvoiceItem(int invoiceId, int itemId, InvoiceItem item) async {
    final res = await _dio.put('${ApiEndpoints.billingInvoices}/$invoiceId/items/$itemId', data: item.toJson());
    return InvoiceItem.fromJson(res.data);
  }

  Future<void> deleteInvoiceItem(int invoiceId, int itemId) async {
    await _dio.delete('${ApiEndpoints.billingInvoices}/$invoiceId/items/$itemId');
  }

  Future<Invoice> draftInvoice(int id) async {
    final res = await _dio.post('${ApiEndpoints.billingInvoices}/$id/draft');
    return Invoice.fromJson(res.data);
  }

  Future<Invoice> sendInvoice(int id) async {
    final res = await _dio.post('${ApiEndpoints.billingInvoices}/$id/send');
    return Invoice.fromJson(res.data);
  }

  Future<Response> getInvoicePdf(int id) async {
    return _dio.get(
      '${ApiEndpoints.billingInvoices}/$id/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
  }
}

// Singleton instance
final apiService = ApiService();
