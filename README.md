# Personal Finance Manager

A Flutter personal-budgeting application for tracking transactions, budgets and savings goals with local persistence.

## Features

- Create, edit, filter and delete income/expense records
- Budget creation and spent-amount tracking
- Savings goals, contributions and progress
- Statistics and chart views
- Theme preferences and Hive-based storage

## Technology stack

Flutter · Dart · Hive · Provider · fl_chart · SharedPreferences · table_calendar

## Getting started

### Prerequisites

- Flutter SDK and Dart compatible with [the project manifest](pubspec.yaml) (Dart constraint: `^3.10.1`).
- A supported device/emulator and the required platform development tools.

### Run locally

```bash
git clone https://github.com/ShaheerAli5/personal_finance_manager-updated.git
cd personal_finance_manager-updated
flutter pub get
flutter run
```

### Development checks

```bash
flutter analyze
flutter test
```

## Code overview

- [`lib/models/`](lib/models/)
- [`lib/providers/transaction_provider.dart`](lib/providers/transaction_provider.dart)
- [`lib/screens/`](lib/screens/)

## Project status

A local personal-finance organizer; it does not connect to banks or execute financial transactions.

Setup commands are provided as a development guide; a build or live deployment has not been verified as part of this documentation update.
