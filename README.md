# MedApp — Healthcare Management Flutter App

A professional Flutter application for hospital/clinic management, covering Doctor, Nurse, and Patient workflows.

---

## Features

### Auth
- Login / Register with role selection (Doctor, Nurse, Patient)
- JWT token-based auth with secure storage
- Forgot password / Reset password flow
- Role-based navigation (Doctor, Nurse, Patient get different dashboards)

### Doctor
- Dashboard with patient stats and recent activity
- Patient list with search, filter by status, infinite scroll
- Patient detail with 4 tabs: Profile, Diagnoses, Prescriptions, Vitals
- Add/Edit/Delete patients
- Add/Edit/Delete diagnoses with priority and status management
- Add/Edit/Delete prescriptions with multiple medicines
- Vitals recording and history

### Nurse
- Ward patients view (filterable by ward ID and priority)
- Nurse notes per patient
- Queue management (add, update status, remove)
- Task management per shift date with completion toggling

### Billing
- Patient search for billing
- Invoice creation with line items
- Insurance provider selection
- Invoice detail view with send/draft actions

---

## Setup

### Prerequisites
- Flutter 3.x SDK
- Dart 3.x
- Android Studio / Xcode

### Install
```bash
cd medapp
flutter pub get
```

### Run
```bash
flutter run
```

### Build
```bash
# Android APK
flutter build apk --release

# iOS
flutter build ipa --release
```

---

## Project Structure

```
lib/
├── main.dart                        # Entry point
├── app.dart                         # Root widget with auth state
├── core/
│   ├── api/
│   │   ├── api_client.dart          # Dio client with interceptors
│   │   └── api_service.dart         # All API methods
│   ├── constants/
│   │   └── app_constants.dart       # URLs, endpoints, keys
│   └── theme/
│       └── app_theme.dart           # Colors, typography, component themes
└── features/
    ├── auth/
    │   ├── data/
    │   │   ├── models/auth_models.dart
    │   │   └── repositories/auth_repository.dart
    │   └── presentation/screens/
    │       ├── login_screen.dart
    │       ├── register_screen.dart
    │       ├── forgot_password_screen.dart
    │       └── profile_screen.dart
    ├── doctor/
    │   └── presentation/screens/
    │       ├── doctor_dashboard_screen.dart
    │       ├── diagnosis_screen.dart
    │       ├── prescription_screen.dart
    │       └── vitals_screen.dart
    ├── patient/
    │   ├── data/models/patient_models.dart
    │   └── presentation/screens/
    │       ├── patient_list_screen.dart
    │       ├── patient_detail_screen.dart
    │       └── add_edit_patient_screen.dart
    ├── nurse/
    │   └── presentation/screens/
    │       └── nurse_dashboard_screen.dart  # Ward + Queue + Tasks
    ├── billing/
    │   └── presentation/screens/
    │       └── billing_screen.dart          # Invoices + line items
    └── shared/
        ├── presentation/
        │   ├── screens/main_shell.dart       # Role-based bottom nav
        │   └── widgets/app_widgets.dart      # Shared UI components
```

---

## API Configuration

Base URL: `http://3.26.10.0:8080`

Protected endpoints automatically include `Authorization: Bearer <token>` via a Dio interceptor. The token is stored securely using `flutter_secure_storage`.

Public endpoints (no auth):
- POST `/auth/login`
- POST `/auth/register`
- POST `/auth/google`
- POST `/auth/apple`
- GET `/auth/check-email`
- GET `/auth/check-username`
- POST `/auth/forgot-password`
- POST `/auth/reset-password`
- POST `/auth/verify`
- GET `/test`

---

## Theme

- **Primary**: Deep Navy `#0A2540`
- **Accent**: Clinical Teal `#00C9A7`
- **Font**: DM Sans (Google Fonts)
- **Radius**: 12–16px cards, 20px modals
- **Style**: Clean, professional medical aesthetic

---

## Key Dependencies

| Package | Purpose |
|---|---|
| `dio` | HTTP client |
| `flutter_secure_storage` | Token storage |
| `google_fonts` | DM Sans typography |
| `shimmer` | Loading placeholders |
| `intl` | Date formatting |
| `logger` | Debug logging |
| `fl_chart` | Charts (ready to use) |
