# Ledger Expense Tracker

A Flutter reference application built with **Clean Architecture**, **Provider**
and **Hive**, designed to demonstrate unit, widget and integration testing.

## Architecture

```
Presentation  ──►  Domain  ◄──  Data
 (Provider/UI)     (entities,      (Hive models,
                    use cases,      data source,
                    repo interface) repo impl)
```

The **domain** layer has no dependency on Flutter, Hive or Provider.

```
lib/
├── core/            # constants, errors, theme, utils, DI
├── data/            # Hive model + adapter, local data source, repository impl
├── domain/          # entities, repository interface, use cases
├── presentation/    # provider, pages, widgets
└── main.dart        # manual dependency injection + app bootstrap
```

### Data flow

```
UI → Provider → Use Case → Repository (interface)
                              → Repository Impl → Local Data Source → Hive
```

## Features

- Dashboard: total / today / transaction count, category breakdown, recents
- Expenses list with search (description + category) and category filters
- Add / edit expense with independent validation
- Expense details with edit and confirm-to-delete
- Insights: monthly/yearly spend broken down by category or month
- Bottom navigation: Home · Expenses · Insights
- Local Hive persistence with first-launch sample data (seeded once)

## Getting started

```bash
flutter pub get
flutter analyze
flutter run
```

## Testing

This app exists mainly as a worked example of how to test a Flutter app at
every level. The Clean Architecture split (domain has no Flutter/Hive/Provider
dependency) is what makes the lower levels of the pyramid possible — business
logic can be exercised without ever standing up a widget tree.

```
              /\
             /  \
            /    \              
           / E2E  \             integration_test/  — a handful of real end-to-end flows
          /--------\
         /          \
        /            \
       /    Widget    \         test/presentation/ — pages render correctly, respond to input
      /                \
     /------------------\
    /                    \
   /                      \
  /          Unit          \    test/domain/       — use cases, pure logic, no Flutter
 /                          \
/                            \
-----------------------------
```

The pyramid shape is a cost/confidence trade-off: unit tests are cheap to
write and run in milliseconds, so there should be many of them covering edge
cases; integration tests are expensive (they build the app and drive real
widgets/devices), so there should be only enough to prove the critical user
journeys work end-to-end. Widget tests sit in between — fast because they run
in a simulated environment with no OS or device, but capable of asserting on
what a user actually sees.

### 1. Unit tests — `test/domain/usecases/`

Unit tests exercise a single unit of logic in isolation, with every
collaborator replaced by a **test double**. Here that unit is a use case
(e.g. `AddExpense`, `ValidateExpense`, `SearchExpenses`), and the collaborator
being replaced is the `ExpenseRepository` interface. Because the domain layer
never imports Flutter or Hive, these tests run in pure Dart — no widget tree,
no device, no I/O — which is what makes them fast enough to run in the
hundreds without slowing anyone down.

The double used here is a **fake**: `test/helpers/fake_expense_repository.dart`
is a real (if simplified) in-memory implementation of `ExpenseRepository`,
as opposed to a **mock** (a recorder of expected calls, verified after the
fact) or a **stub** (returns canned answers and nothing else). A fake behaves
like the real thing closely enough to test actual data flow — add an
expense, then read it back — while a mock would only assert that `addExpense`
was called with certain arguments.

```dart
test('throws ValidationException and never touches the repository '
    'when the amount is invalid', () async {
  final repo = FakeExpenseRepository();
  final usecase = AddExpense(repo, const ValidateExpense());
  final expense = buildExpense(amount: 0);

  await expectLater(() => usecase(expense), throwsA(isA<ValidationException>()));
  expect(repo.addedCalls, isEmpty); // never reached the repository
});
```

Run just these:

```bash
flutter test test/domain/
```

### 2. Widget tests — `test/presentation/`

Widget tests render a widget (or a whole page) into an offscreen test binding
and interact with it — tapping, typing, scrolling — without a real device,
OS, or GPU. They're the right level for "does the UI do the right thing":
does the search field narrow the list, does an invalid form show an error,
does tapping a category chip re-filter the results.

Because widget tests still need *something* behind the UI, the fake
repository reappears here, wired through `ExpenseProvider` via
`test/helpers/pump_ledger_app.dart` / `build_test_use_cases.dart` — the real
Provider and real use cases run against fake, in-memory data instead of Hive.
This is **dependency injection enabling test isolation**: production code
doesn't know or care that its repository is fake.

Widget tests find things the same way a real user's assistive tech or a
real integration test would — by `Key`, text, or widget type — which is why
every control a test needs to reach has a stable `Key` defined once in
`lib/core/constants/widget_keys.dart` rather than being re-derived per test.

```dart
testWidgets('typing in the search field narrows the list', (tester) async {
  final repo = FakeExpenseRepository([
    buildExpense(id: '1', description: 'Lunch'),
    buildExpense(id: '2', description: 'Uber Ride'),
  ]);
  await _pumpExpenses(tester, repo);

  await tester.enterText(find.byKey(WidgetKeys.searchExpenseField), 'lunch');
  await tester.pump();

  expect(find.text('Lunch'), findsOneWidget);
  expect(find.text('Uber Ride'), findsNothing);
});
```

`tester.pump()` advances one frame — widget tests use a virtual clock, so
animations and async work only progress when you explicitly pump; nothing
happens on its own the way it does on a real device.

Run just these:

```bash
flutter test test/presentation/
```

### 3. Integration tests — `integration_test/app_test.dart`

Integration tests compile and install the actual app onto a real or emulated
device and drive it exactly as a user would, with real Hive persistence, real
navigation, and no fakes anywhere. They're slow (each run rebuilds and
reinstalls the APK) and comparatively few in number, but they're the only
level that catches issues *between* the pieces unit and widget tests verify
separately — wiring mistakes, real persistence bugs, real navigation timing.

```dart
testWidgets('Search: entering "Lunch" narrows the expenses list', (tester) async {
  await _resetAndLaunch(tester); // wipes Hive, reseeds sample data
  await tester.tap(find.byKey(WidgetKeys.navExpenses));
  await tester.pumpAndSettle();

  await tester.enterText(find.byKey(WidgetKeys.searchExpenseField), 'Lunch');
  await tester.pumpAndSettle();

  expect(find.text('Lunch'), findsOneWidget);
  expect(find.text('Uber Ride'), findsNothing);
});
```

A few things only matter at this level, and the suite leans on them
deliberately:

- **`pumpAndSettle()` vs `pump()`** — on a real device, animations run on a
  real clock regardless of what the test does, so integration tests use
  `pumpAndSettle()` (pump repeatedly until nothing is scheduled to
  rebuild/animate) rather than manually advancing frame-by-frame.
- **Finders can collide** — two visually distinct widgets can share the same
  `Icon`/`Text`, and a `tap()` on an ambiguous finder throws. Every
  interactive target here is looked up by a unique `Key` for exactly this
  reason.
- **Off-screen widgets aren't in the tree** — a plain `ListView(children: […])`
  only *builds* the children near the viewport; a widget below the fold
  (e.g. the Save button on a long form, or "Recent transactions" under the
  dashboard's summary cards) won't be found by a finder until it's scrolled
  into view with `dragUntilVisible`/`ensureVisible`.

Requires a connected device or running emulator:

```bash
flutter devices                                   # confirm a target is available
flutter test integration_test/app_test.dart -d <device-id>
```

### Test helpers — `test/helpers/`

| File | Purpose |
|---|---|
| `fake_expense_repository.dart` | In-memory `ExpenseRepository` fake shared by unit and widget tests |
| `expense_factory.dart` | Builds a valid `Expense` with sensible defaults, overridable per test |
| `build_test_use_cases.dart` | Wires the real use cases against a fake repository |
| `pump_ledger_app.dart` | Pumps the real `HomePage` shell with a pre-loaded `ExpenseProvider`, bypassing the Hive bootstrap in `main.dart` |

### Running everything

```bash
flutter test                                          # all unit + widget tests
flutter test integration_test/app_test.dart -d <id>    # end-to-end, needs a device
```
