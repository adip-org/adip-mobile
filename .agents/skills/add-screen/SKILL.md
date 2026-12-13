---
name: add-screen
description: Use when building or changing any FarmWise screen (A01, F01–F05, E01–E04 or a new one). Turns the HTML design into a Flutter screen with route, provider, all states, strings and tests.
---

# Add a screen

Follow every step in order. Do not skip a step because the screen "looks simple".

## Step 0: Know what you are building

1. Get the **screen ID** (for example `F03`). If you only have a description, find the ID in
   `docs/design/screens/README.md`.
2. Check the screen is **in scope**: it is not in the "⚠ Do not build" list of that README.
   If it is, stop and tell the person.
3. Read these files:
   - every `docs/design/screens/<ID>*.dc.html` (base screen + all its variants)
   - `docs/design/ui-standards.md` (route, role, owner)
   - the guide for the owning area in `docs/features/` (e.g. `crop-reporting.md`)
4. Write down, in your reply, a short table before coding:

   | Item | Value |
   |---|---|
   | Route | e.g. `/cases` |
   | Role | farmer / extension_worker / signed out |
   | Feature folder | e.g. `case_history` |
   | Data needed | which repository method(s) |
   | Taps go to | from `href` links in the HTML |
   | States | loading, empty, error, forbidden/signed-out, success (+ submitting for forms) |

5. If the repository method you need does not exist yet, do the
   `connect-endpoint` skill first (the fake version is enough to start).

## Step 1: Strings

Add every user-visible text from the HTML to `lib/l10n/app_en.arb` with a key named
`<screenId><Thing>`, e.g. `f03EmptyTitle`. Never type text directly into widgets.

## Step 2: Write the widget tests first (they must fail)

Create `test/features/<feature>/presentation/screens/<screen>_screen_test.dart`.
Override the repository provider with the **fake** repository. Write one test per state:

```dart
testWidgets('F03 shows empty state with New report action', (tester) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [caseRepositoryProvider.overrideWithValue(FakeCaseRepository.empty())],
    child: const TestApp(child: CaseHistoryScreen()),
  ));
  await tester.pumpAndSettle();
  expect(find.text('No reports yet'), findsOneWidget);   // text from the ARB file
  expect(find.widgetWithText(FilledButton, 'New report'), findsOneWidget);
});
```

Minimum tests: loading, empty, error shows retry and retry calls the repository again,
success shows the data, and any button navigates to the right route.
Run `flutter test <that file>` and **see them fail**.

## Step 3: Build the screen

Files (only the ones you need):

```text
lib/features/<feature>/presentation/providers/<screen>_provider.dart
lib/features/<feature>/presentation/screens/<screen>_screen.dart
lib/features/<feature>/presentation/widgets/<piece>.dart
```

Rules:
- The provider calls the repository. The screen watches the provider (`AsyncValue`) and
  renders `loading` / `error` / `data` (and empty when the data is empty).
- Build layout from the HTML: map each block to a shared widget from `lib/core/widgets/`
  (button, input, status pill, card, stat tile, list row, empty/error view).
  If a needed widget does not exist, do the `farmwise-ui` skill first.
- Hex colours in the HTML → token names in `lib/app/theme/` (`#00774A` → `FwColors.field`, etc.).
  Pixel sizes → `FwSpacing` / `FwRadius` values.
- Status words come from the lifecycle labels in `docs/design/design-conventions.md` §7.
- Forms: disable the submit button while submitting; keep typed values when there is an error;
  show field errors under the field.
- A 401 is handled by the shared session provider. Do not handle it in the screen.

## Step 4: Route

Add the route in `lib/app/router.dart` with a named constant. Check the role guard:
farmer routes only for farmers, expert routes only for extension workers.
`router.dart` is owned by Henok: keep the change small and mention it in the PR.

## Step 5: Make tests pass, then check it by eye

1. `flutter test`: all pass.
2. `flutter analyze`: no issues.
3. Run with mocks: `flutter run --dart-define-from-file=config/dev.json --dart-define=USE_MOCKS=true`.
4. Compare with the HTML artboard. Check: 360dp width, 200% text size
   (Android Settings → Font size), every state, back navigation.
5. Optional, if your tool has the Impeccable skill: run its `audit`, then `polish`.

## Done checklist (copy into the PR)

- [ ] Screen ID, route and role match `docs/design/screens/README.md`
- [ ] All states render: loading, empty, error+retry, forbidden/signed-out, success (+ submitting)
- [ ] No hex colours, font sizes or hard-coded text in the screen
- [ ] Widget tests for every state; `flutter test` and `flutter analyze` pass (paste output)
- [ ] Checked at 360dp and 200% text size; screenshot labelled **mock** or **real**
