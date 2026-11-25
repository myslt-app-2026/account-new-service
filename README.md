# Account New Service

Standalone Flutter source extracted from the uploaded MySLT project. Starts at Account Services. No original app login or backend needed for demo.

## Run
Install Flutter 3.35 or newer. Open this folder in VS Code terminal. Generate local platform scaffolding (not bundled):

```sh
flutter create --platforms=android,web --project-name account_new_service .
flutter pub get
flutter run -d chrome
```
For Android use `flutter devices` and `flutter run -d DEVICE_ID`.

## Scope
Original dashboard, reconnection steps, relocation, transfer ownership, vacation, package migration and shared widgets preserved. New demo forms for termination, refund and general requests were added since the original dashboard only showed snackbars for them. The home fallback now returns to the dashboard. Account/profile/bill providers use original mock data rather than live APIs. Original OTP accepts any six digits; submission is simulated, not persisted or transmitted. Never enter real customer information. No credentials or original backend included. Flutter SDK was unavailable in the extraction environment, so no compile/runtime verification was performed.

## Git
Create an empty repository named `account-new-service` under your organization. Run `git init`, `git add .`, `git commit -m "Initial account services module"`, `git branch -M main`, `git remote add origin https://github.com/YOUR-ORG/account-new-service.git`, `git push -u origin main`. Replace YOUR-ORG with your actual organization.
