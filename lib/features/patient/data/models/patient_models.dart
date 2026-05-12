// lib/features/patient/data/models/patient_models.dart

class Patient {
  final int? id;
  final String firstName;
  final String lastName;
  final String? gender;
  final String? dateOfBirth;
  final String? phone;
  final String? email;
  final String? address;
  final String? status;
  final String? wardId;
  final String? priority;
  final String? createdAt;

  Patient({
    this.id,
    required this.firstName,
    required this.lastName,
    this.gender,
    this.dateOfBirth,
    this.phone,
    this.email,
    this.address,
    this.status,
    this.wardId,
    this.priority,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
    id: json['id'],
    firstName: json['firstName'] ?? '',
    lastName: json['lastName'] ?? '',
    gender: json['gender'],
    dateOfBirth: json['dateOfBirth'],
    phone: json['phone'],
    email: json['email'],
    address: json['address'],
    status: json['status'],
    wardId: json['wardId'],
    priority: json['priority'],
    createdAt: json['createdAt'],
  );

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    if (gender != null) 'gender': gender,
    if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
    if (phone != null) 'phone': phone,
    if (email != null) 'email': email,
    if (address != null) 'address': address,
    if (status != null) 'status': status,
    if (wardId != null) 'wardId': wardId,
    if (priority != null) 'priority': priority,
  };
}

class PatientHistory {
  final List<dynamic> entries;
  PatientHistory({required this.entries});
  factory PatientHistory.fromJson(Map<String, dynamic> json) =>
      PatientHistory(entries: json['entries'] ?? json['history'] ?? []);
}

class Vitals {
  final int? id;
  final int? patientId;
  final double? bloodPressureSystolic;
  final double? bloodPressureDiastolic;
  final double? heartRate;
  final double? temperature;
  final double? oxygenSaturation;
  final double? weight;
  final double? height;
  final String? recordedAt;
  final String? notes;

  Vitals({
    this.id,
    this.patientId,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.temperature,
    this.oxygenSaturation,
    this.weight,
    this.height,
    this.recordedAt,
    this.notes,
  });

  factory Vitals.fromJson(Map<String, dynamic> json) => Vitals(
    id: json['id'],
    patientId: json['patientId'],
    bloodPressureSystolic: (json['bloodPressureSystolic'] as num?)?.toDouble(),
    bloodPressureDiastolic: (json['bloodPressureDiastolic'] as num?)?.toDouble(),
    heartRate: (json['heartRate'] as num?)?.toDouble(),
    temperature: (json['temperature'] as num?)?.toDouble(),
    oxygenSaturation: (json['oxygenSaturation'] as num?)?.toDouble(),
    weight: (json['weight'] as num?)?.toDouble(),
    height: (json['height'] as num?)?.toDouble(),
    recordedAt: json['recordedAt'],
    notes: json['notes'],
  );

  Map<String, dynamic> toJson() => {
    if (patientId != null) 'patientId': patientId,
    if (bloodPressureSystolic != null) 'bloodPressureSystolic': bloodPressureSystolic,
    if (bloodPressureDiastolic != null) 'bloodPressureDiastolic': bloodPressureDiastolic,
    if (heartRate != null) 'heartRate': heartRate,
    if (temperature != null) 'temperature': temperature,
    if (oxygenSaturation != null) 'oxygenSaturation': oxygenSaturation,
    if (weight != null) 'weight': weight,
    if (height != null) 'height': height,
    if (recordedAt != null) 'recordedAt': recordedAt,
    if (notes != null) 'notes': notes,
  };
}

// ── Diagnosis ───────────────────────────────────────────────────────────────

class Diagnosis {
  final int? id;
  final int? patientId;
  final String? diagnosisDate;
  final String? conditionName;
  final String? notes;
  final String? doctorName;
  final String? priority;
  final String? status;
  final String? createdAt;

  Diagnosis({
    this.id,
    this.patientId,
    this.diagnosisDate,
    this.conditionName,
    this.notes,
    this.doctorName,
    this.priority,
    this.status,
    this.createdAt,
  });

  factory Diagnosis.fromJson(Map<String, dynamic> json) => Diagnosis(
    id: json['id'],
    patientId: json['patientId'],
    diagnosisDate: json['diagnosisDate'],
    conditionName: json['conditionName'],
    notes: json['notes'],
    doctorName: json['doctorName'],
    priority: json['priority'],
    status: json['status'],
    createdAt: json['createdAt'],
  );

  Map<String, dynamic> toJson() => {
    if (patientId != null) 'patientId': patientId,
    if (diagnosisDate != null) 'diagnosisDate': diagnosisDate,
    if (conditionName != null) 'conditionName': conditionName,
    if (notes != null) 'notes': notes,
    if (doctorName != null) 'doctorName': doctorName,
    if (priority != null) 'priority': priority,
    if (status != null) 'status': status,
  };
}

// ── Prescription ─────────────────────────────────────────────────────────────

class PrescriptionMedicine {
  final int? id;
  final String medicineName;
  final String? dosage;
  final String? frequency;
  final int? durationDays;

  PrescriptionMedicine({
    this.id,
    required this.medicineName,
    this.dosage,
    this.frequency,
    this.durationDays,
  });

  factory PrescriptionMedicine.fromJson(Map<String, dynamic> json) =>
      PrescriptionMedicine(
        id: json['id'],
        medicineName: json['medicineName'] ?? '',
        dosage: json['dosage'],
        frequency: json['frequency'],
        durationDays: json['durationDays'],
      );

  Map<String, dynamic> toJson() => {
    'medicineName': medicineName,
    if (dosage != null) 'dosage': dosage,
    if (frequency != null) 'frequency': frequency,
    if (durationDays != null) 'durationDays': durationDays,
  };
}

class Prescription {
  final int? id;
  final int? patientId;
  final String? prescribedDate;
  final String? instructions;
  final String? doctorName;
  final String? status;
  final List<PrescriptionMedicine> medicines;
  final String? createdAt;

  Prescription({
    this.id,
    this.patientId,
    this.prescribedDate,
    this.instructions,
    this.doctorName,
    this.status,
    this.medicines = const [],
    this.createdAt,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
    id: json['id'],
    patientId: json['patientId'],
    prescribedDate: json['prescribedDate'],
    instructions: json['instructions'],
    doctorName: json['doctorName'],
    status: json['status'],
    medicines: (json['medicines'] as List?)
        ?.map((m) => PrescriptionMedicine.fromJson(m))
        .toList() ?? [],
    createdAt: json['createdAt'],
  );

  Map<String, dynamic> toJson() => {
    if (patientId != null) 'patientId': patientId,
    if (prescribedDate != null) 'prescribedDate': prescribedDate,
    if (instructions != null) 'instructions': instructions,
    if (doctorName != null) 'doctorName': doctorName,
    if (status != null) 'status': status,
    'medicines': medicines.map((m) => m.toJson()).toList(),
  };
}

// ── Billing ──────────────────────────────────────────────────────────────────

class Invoice {
  final int? id;
  final int? patientId;
  final String? patientName;
  final String? status;
  final double? totalAmount;
  final String? insuranceProvider;
  final List<InvoiceItem> items;
  final String? createdAt;
  final String? dueDate;

  Invoice({
    this.id,
    this.patientId,
    this.patientName,
    this.status,
    this.totalAmount,
    this.insuranceProvider,
    this.items = const [],
    this.createdAt,
    this.dueDate,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: json['id'],
    patientId: json['patientId'],
    patientName: json['patientName'],
    status: json['status'],
    totalAmount: (json['totalAmount'] as num?)?.toDouble(),
    insuranceProvider: json['insuranceProvider'],
    items: (json['items'] as List?)
        ?.map((i) => InvoiceItem.fromJson(i))
        .toList() ?? [],
    createdAt: json['createdAt'],
    dueDate: json['dueDate'],
  );

  Map<String, dynamic> toJson() => {
    if (patientId != null) 'patientId': patientId,
    if (status != null) 'status': status,
    if (totalAmount != null) 'totalAmount': totalAmount,
    if (insuranceProvider != null) 'insuranceProvider': insuranceProvider,
    if (dueDate != null) 'dueDate': dueDate,
  };
}

class InvoiceItem {
  final int? id;
  final String? description;
  final double? unitPrice;
  final int? quantity;
  final double? totalPrice;

  InvoiceItem({
    this.id,
    this.description,
    this.unitPrice,
    this.quantity,
    this.totalPrice,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
    id: json['id'],
    description: json['description'],
    unitPrice: (json['unitPrice'] as num?)?.toDouble(),
    quantity: json['quantity'],
    totalPrice: (json['totalPrice'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    if (description != null) 'description': description,
    if (unitPrice != null) 'unitPrice': unitPrice,
    if (quantity != null) 'quantity': quantity,
  };
}

// ── Queue / Task ─────────────────────────────────────────────────────────────

class QueueEntry {
  final int? id;
  final int? patientId;
  final String? patientName;
  final String? status;
  final String? priority;
  final String? reason;
  final String? createdAt;
  final int? position;

  QueueEntry({
    this.id,
    this.patientId,
    this.patientName,
    this.status,
    this.priority,
    this.reason,
    this.createdAt,
    this.position,
  });

  factory QueueEntry.fromJson(Map<String, dynamic> json) => QueueEntry(
    id: json['id'],
    patientId: json['patientId'],
    patientName: json['patientName'],
    status: json['status'],
    priority: json['priority'],
    reason: json['reason'],
    createdAt: json['createdAt'],
    position: json['position'],
  );

  Map<String, dynamic> toJson() => {
    if (patientId != null) 'patientId': patientId,
    if (status != null) 'status': status,
    if (priority != null) 'priority': priority,
    if (reason != null) 'reason': reason,
  };
}

class NurseTask {
  final int? id;
  final String? description;
  final String? status;
  final String? wardId;
  final String? shiftDate;
  final String? assignedTo;
  final String? priority;

  NurseTask({
    this.id,
    this.description,
    this.status,
    this.wardId,
    this.shiftDate,
    this.assignedTo,
    this.priority,
  });

  factory NurseTask.fromJson(Map<String, dynamic> json) => NurseTask(
    id: json['id'],
    description: json['description'],
    status: json['status'],
    wardId: json['wardId'],
    shiftDate: json['shiftDate'],
    assignedTo: json['assignedTo'],
    priority: json['priority'],
  );

  Map<String, dynamic> toJson() => {
    if (description != null) 'description': description,
    if (status != null) 'status': status,
    if (wardId != null) 'wardId': wardId,
    if (shiftDate != null) 'shiftDate': shiftDate,
    if (assignedTo != null) 'assignedTo': assignedTo,
    if (priority != null) 'priority': priority,
  };
}

// ── Dashboard ─────────────────────────────────────────────────────────────────

class DoctorDashboard {
  final int? totalPatients;
  final List<Patient> recentPatients;
  final Map<String, dynamic>? healthSnapshot;
  final List<dynamic> activity;

  DoctorDashboard({
    this.totalPatients,
    this.recentPatients = const [],
    this.healthSnapshot,
    this.activity = const [],
  });

  factory DoctorDashboard.fromJson(Map<String, dynamic> json) => DoctorDashboard(
    totalPatients: json['totalPatients'],
    recentPatients: (json['recentPatients'] as List?)
        ?.map((p) => Patient.fromJson(p))
        .toList() ?? [],
    healthSnapshot: json['healthSnapshot'],
    activity: json['activity'] ?? [],
  );
}

class InsuranceProvider {
  final int? id;
  final String name;
  final String? code;

  InsuranceProvider({this.id, required this.name, this.code});

  factory InsuranceProvider.fromJson(Map<String, dynamic> json) =>
      InsuranceProvider(
        id: json['id'],
        name: json['name'] ?? '',
        code: json['code'],
      );
}
