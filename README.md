# Expense Tracker with Riverpod

**Take control of your money.**

A Flutter application (web and Android targets) for tracking personal expenses and income in an in-memory, single-user environment. The application provides a dashboard, expense and income management, reports with period filters and a donut chart, monthly category budgets, savings goals, and a settings area for profile, currency, theme, and notification preferences.

## Project Overview

**What it does**

Expense Tracker lets a user record income and expenses, view totals, breakdowns, and recent activity, and keep budgets and savings goals per month. Data is kept in memory; nothing is stored on a server.

**The problem it aims to solve**

Personal finance information is often scattered across notes, spreadsheets, and paper records. This project brings the common tracking needs — adding, editing, and deleting entries; filtering by category; comparing income and spending over time; monitoring budget progress; and saving goals — into one simple interface.

**Who can use it**

Anyone who wants a lightweight, offline-first way to track day-to-day money movements in a Flutter application.

**Main purpose**

To demonstrate a complete, Riverpod-based Flutter application with clean feature separation, reusable widgets, responsive layouts, and widget tests covering the main flows.

## Features

### Dashboard

- Net balance.
- Total income and expenses (`Total Income minus Total Expenses`).
- Recent transactions.
- Monthly spending overview.
- Quick actions: `Add Expense` and `Add Income`.

### Expense Management

- Add, edit, and delete expenses (via the add/edit form and the transaction list actions).
- Expense categories: `Food`, `Transport`, `Shopping`, `Bills`, `Entertainment`, `Health`, `Other`.
- Transaction history.
- Category filtering (All plus each category).

### Income Management

- Add, edit, and delete income (via the add/edit form and the income list actions).
- Income categories: `Salary`, `Freelance`, `Business`, `Gift`, `Other`.
- Income summaries (total, average, top source, and entry count).

### Reports and Analytics

- Income and expense reports (separate tabs).
- Weekly, monthly, and yearly period filters.
- Category breakdowns.
- A donut chart for income/expense composition.
- Spending statistics: `Total Spending`, `Average Spending`, `Highest Category`, `Entries` for expenses; `Total Income`, `Average Income`, `Top Source`, `Entries` for income.
- Month and year selection for the report.

### Budgets

- Monthly category budgets (Plan → Budgets).
- Spending progress per budgeted category.
- Status indicators: `Over budget`, `Near limit`, `On track`.

### Savings Goals

- Create and manage savings goals (add, edit, delete).
- Add money to a goal (`Add money`).
- Track progress and completion (a completed goal shows a completion badge).

### Settings

- Profile editing (display name and email).
- Currency selection (USD, ETB, EUR, GBP).
- Light and dark themes.
- Notification preferences: budget limit alerts, savings goal reminders, weekly spending summaries.
- Privacy and application information screens.

## Screenshots

### Home Screen
![Home Screen](screenshots/home.png)

### Transactions
![Transactions](screenshots/transactions.png)

### Add Expense
![Add Expense](screenshots/add_expense.png)

### Reports
![Reports](screenshots/reports.png)

### Budgets
![Budgets](screenshots/budgets.png)

### Savings Goals
![Savings Goals](screenshots/savings_goals.png)

### Settings
![Settings](screenshots/settings.png)

### Dark Theme
![Dark Theme](screenshots/dark_theme.png)

### Additional Screen
![Additional Screen](screenshots/additional_screen.png)

> Screenshot names and descriptions:
> - `home.png` — Home dashboard showing net balance, total income/expenses, and quick actions
> - `transactions.png` — Transaction history list with category filtering
> - `add_expense.png` — Add/Edit Expense form
> - `reports.png` — Reports tab with period filters and donut chart
> - `budgets.png` — Budgets screen showing category progress and status indicators
> - `savings_goals.png` — Savings Goals screen with progress tracking
> - `settings.png` — Settings screen with currency, theme, and notification preferences
> - `dark_theme.png` — Dark theme variant of the home screen
> - `additional_screen.png` — Additional application screen (e.g., app info or profile)

## Technologies Used

| Technology | Purpose |
| --- | --- |
| Flutter | UI framework (Material widgets, responsive layouts, routing) |
| Dart | Application language |
| Riverpod (`flutter_riverpod` ^3.0.0) | State management and dependency injection |
| `flutter_lints` (dev) | Linting rules |
| `flutter_test` (dev) | Widget and unit tests |
| Material Design | Icons and Material widgets |

Dependencies are declared in `pubspec.yaml`; no other third-party packages are used.

## Project Architecture

The project follows a feature-first structure. Each feature under `lib/features/` is split into `models/`, `data/` (in-memory repositories), and `presentation/` (providers, screens, widgets). Shared code lives in `lib/main.dart`, plus theme and utility files.

```text
lib/
├── main.dart
└── features/
    ├── budgets/
    │   ├── data/
    │   │   ├── budget_repository.dart
    │   │   └── savings_goal_repository.dart
    │   ├── models/
    │   │   ├── budget.dart
    │   │   └── savings_goal.dart
    │   └── presentation/
    │       ├── providers/
    │       │   ├── budget_providers.dart
    │       │   └── savings_goal_providers.dart
    │       └── screens/
    │           ├── budget_form_screen.dart
    │           ├── plan_screen.dart
    │           └── savings_goal_form_screen.dart
    ├── expenses/
    │   ├── data/
    │   │   └── expense_repository.dart
    │   ├── models/
    │   │   └── expense.dart
    │   └── presentation/
    │       ├── amount_formatter.dart
    │       ├── providers/
    │       │   ├── expense_providers.dart
    │       │   └── report_providers.dart
    │       ├── screens/
    │       │   ├── app_shell.dart
    │       │   ├── expense_form_screen.dart
    │       │   ├── expense_list_screen.dart
    │       │   ├── home_screen.dart
    │       │   ├── report_screen.dart
    │       │   └── transactions_screen.dart
    │       ├── theme/
    │       │   └── app_colors.dart
    │       └── widgets/
    │           ├── category_icon.dart
    │           ├── expense_card.dart
    │           ├── expense_summary.dart
    │           └── report_donut_chart.dart
    ├── income/
    │   ├── data/
    │   │   └── income_repository.dart
    │   ├── models/
    │   │   └── income.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── income_providers.dart
    │       └── screens/
    │           ├── income_form_screen.dart
    │           └── income_screen.dart
    └── settings/
        ├── models/
        │   ├── app_currency.dart
        │   ├── notification_preferences.dart
        │   └── user_profile.dart
        ├── presentation/
        │   ├── screens/
        │   │   ├── app_info_screen.dart
        │   │   ├── edit_profile_screen.dart
        │   │   ├── privacy_info_screen.dart
        │   │   └── settings_screen.dart
        │   └── widgets/
        │       └── settings_section.dart
        ├── providers/
        │   └── settings_providers.dart
        └── theme/
            └── fiscus_theme.dart
```

Responsibilities:

- **Models** (`models/`): immutable data classes (`Expense`, `Income`, `Budget`, `SavingsGoal`, `AppCurrency`, `NotificationPreferences`, `UserProfile`) with `copyWith` support.
- **Repositories** (`data/`): in-memory data sources with `fetch*` and mutation methods; instances are provided through repository providers.
- **Providers** (`presentation/providers/`): Riverpod `Provider`, `NotifierProvider`, and `AsyncNotifierProvider` definitions; derived providers compute totals, filters, and aggregates from the list providers.
- **Screens** (`presentation/screens/`): one screen per feature area, plus the app shell with bottom navigation and tab navigation.
- **Widgets** (`presentation/widgets/`): reusable presentational widgets (expense cards, summaries, category icons, donut chart).
- **Theme and utilities**: `lib/features/settings/theme/fiscus_theme.dart` (light/dark themes), `lib/features/expenses/presentation/theme/app_colors.dart` (color palette), and `lib/features/expenses/presentation/amount_formatter.dart` (currency formatting helpers).

## State Management

The app uses Riverpod. Key points:

- **Repository providers** (`Provider`): create repository instances (`expenseRepositoryProvider`, `incomeRepositoryProvider`, `budgetRepositoryProvider`, `savingsGoalRepositoryProvider`). Repositories hold the in-memory data and expose `fetch*` and mutation methods.
- **List notifiers** (`AsyncNotifierProvider`): expose the loaded lists as `AsyncValue` (`expenseListProvider`, `incomeListProvider`, `budgetListProvider`, `savingsGoalListProvider`). They load data on build and update the state after add/update/delete.
- **Simple notifiers** (`NotifierProvider`): hold selections and preferences (`selectedCategoryProvider`, `reportPeriodProvider`, `reportTabProvider`, `planTabProvider`, `planMonthProvider`, `reportMonthProvider`, `currencyProvider`, `themeModeProvider`, `notificationPreferencesProvider`, `userProfileProvider`).
- **Derived providers** (`Provider`): compute aggregates from the list providers (for example `totalAmountProvider`, `categoryTotalsProvider`, `totalIncomeProvider`, `netBalanceProvider`, `budgetsForSelectedMonthProvider`, `totalBudgetedForMonthProvider`, and the report/budget/goal summary providers).
- **Data flow**: repositories read/write the in-memory data; notifiers observe repository results and update state; widgets use `ref.watch` to rebuild when a watched provider changes, and `ref.read` to trigger actions (add, update, delete, refresh, set selection).
- The root widget is wrapped in a `ProviderScope` (in `lib/main.dart`), so a single container supplies all providers.

## Currency and Theme

**Supported currencies**: USD (`$`), ETB (`Br`), EUR (`€`), GBP (`£`). The default is USD. Changing the currency updates the display formatting through `currencyProvider` and the derived `moneyFormatterProvider`; amounts are not converted between currencies.

**Formatting**: amounts are shown with the currency symbol, thousands separators, and two decimal digits (for `Br` a space is used after the symbol). For example, `1234.5` with EUR renders as `€1,234.50`.

**Themes**: the app is wrapped in a `MaterialApp` with `themeMode` driven by `themeModeProvider`. Light and dark themes are defined in `lib/features/settings/theme/fiscus_theme.dart` (`buildFiscusLightTheme` and `buildFiscusDarkTheme`). The theme can be switched in Settings.

## Installation and Setup

1. Install the Flutter SDK (Dart SDK constraint `^3.14.2`).
2. Verify the installation with `flutter doctor`.
3. Obtain the project source (clone or copy the project folder).
4. Navigate to the project directory:
   ```bash
   cd "Expense Tracker with Riverpod/expense_tracker"
   ```
5. Run `flutter pub get`.
6. Run the application:
   ```bash
   flutter run
   ```

To run in Chrome instead:

```bash
flutter run -d chrome
```

## Testing

The test suite is located in `test/` and uses `flutter_test` plus plain Dart unit tests.

- `test/widget_test.dart` — 1 widget test: Home dashboard loads and shows core finance sections.
- `test/settings_test.dart` — 9 tests: currency selection updates amounts across screens immediately; theme mode switches between light and dark; profile editing validates and updates the profile; notification preferences toggles update provider state; currency bottom sheet updates the selected currency; app info shows app name and version; settings screen renders at 320px in light and dark without overflow; settings sub-screens render at 320px in dark mode without overflow; plus a unit test for `formatCurrency` with supported symbols.
- `test/plan_test.dart` — 4 tests: budget notifier prevents duplicate category+month and supports edit/delete; budget derived spending uses selected month real expenses and updates status; savings goals track contributions separately and complete cleanly; Plan screen renders budgets, goals and 320px layout without overflow.
- `test/stage6_integration_test.dart` — 9 tests: branding and bottom navigation; complete expense flow; complete income flow; report period filters, month/year picker, percentages and empty states; savings goals CRUD, add money, completion and separation from income/expenses; settings currency, theme, profile, notifications, privacy and app info integration; and responsive full-app sweeps at 320px, 375px, and 1200px in light and dark themes.

Run all tests with:

```bash
flutter test
```

The full suite currently passes (23 tests).

## Current Limitations

- Data is stored in memory and resets when the application restarts.
- Currency selection changes display formatting only; there is no exchange-rate conversion.
- Notification preferences are stored in memory and do not send real notifications.
- Profile information is session-only.
- No backend or database is currently connected.

## Future Improvements

These are ideas for future stages, not implemented features:

- Local data persistence (shared_preferences, hive, or a database).
- Cloud synchronization.
- Authentication.
- Actual notification delivery.
- Exchange-rate integration for currency conversion.
- Data export and backup.

## License

No license file has been specified for this project.
