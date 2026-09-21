# Progress Form — Architecture

## File structure

```
lib/src/features/progressForm/
└── ui/
    └── MiProgressForm/
        ├── MiProgressFormBuilder.dart    # Factory builder
        └── MiProgressForm.dart           # Widget implementation
```

Only 2 files; all state management and rendering is in `MiProgressForm`.

## MiProgressFormBuilder

**File:** `ui/MiProgressForm/MiProgressFormBuilder.dart`

Factory builder that extracts config and passes to widget:

```dart
@override
Widget build(Map component, MiFactory factory, MiCubit cubit, Map widgetArgs) {
  return MiProgressForm(
    mainTitle: ParamDeprecated.nullable<String, String>(component['mainTitle']),
    mainSubTitle: ParamDeprecated.nullable<String, String>(component['mainSubTitle']),
    mainHeading: ParamDeprecated.nullable<Widget, Map>(
        factory.resolve(component['mainHeading'], cubit, widgetArgs)),
    sections: ParamDeprecated.nullable<List, List>(component['sections']),
    // ... layout params
  );
}
```

- **componentName:** `"progressForm"`
- Parses all standard layout params (color, width, padding, margin, alignment).
- Resolves `mainHeading` custom widget if provided.

## MiProgressForm

**File:** `ui/MiProgressForm/MiProgressForm.dart` (798 lines)

Core widget that manages the entire multi-step flow:

### State tracking

```dart
static const sectionIndexKey = "\${sectionIndex}";
static const pageIndexKey = "\${pageIndex}";

int get currentSectionIndex =>
    cubit?.getData(key: sectionIndexKey, widgetArgs: {}) ?? 0;

int get currentPageIndex =>
    cubit?.getData(key: pageIndexKey, widgetArgs: {}) ?? 0;
```

### Resolution methods

- **`resolvedSections`** — Iterates `sections.value` and resolves dynamic values (state refs, expressions).
- **`resolvedPages(Map currentSection)`** — Resolves pages list from current section.

### Main layout rendering

`buildWidget()` uses `ResponsiveBuilder` to get layout type and constraints, then:

1. **Sidebar rendering** (if not hidden and not compact):
   - `buildSideBar()` — Shows main heading, progress indicator (dotted line with section buttons).
   - `buildProgressIndicatorButtons()` — Renders each section with status (done/current/pending).

2. **Body rendering**:
   - `buildBody()` — Header with main title, linear progress (mobile), page title/subtitle, fields.
   - `buildFields()` — Renders form fields in a responsive Wrap grid.
   - Supports both `fields` array and `listKey` + `childComponent` for dynamic lists.

3. **Navigation buttons** (bottom fixed):
   - `buildNextButton()` — Forward button with enabled condition.
   - `buildPreviousButton()` — Back button; hidden on first page/section.

### Navigation logic

**Next step:**

```dart
void nextStep({required Map page}) {
  if (currentPageIndex + 1 < pages.length) {
    // More pages in this section
    cubit?.invokeAction(action: [
      {actionType: ValidateFormAction.actionType},
      onNextAction,
      {actionType: "updateData", key: pageIndexKey, value: currentPageIndex + 1}
    ]);
  } else if (currentSectionIndex + 1 < sections.length) {
    // Move to next section's first page
    cubit?.invokeAction(action: [
      {actionType: ValidateFormAction.actionType},
      onNextAction,
      {actionType: "updateData", key: sectionIndexKey, value: currentSectionIndex + 1},
      {actionType: "updateData", key: pageIndexKey, value: 0}
    ]);
  }
}
```

**Previous step:**

```dart
void previousStep({required Map page}) {
  if (currentPageIndex > 0) {
    cubit?.invokeAction(action: [
      onPreviousAction,
      {actionType: "updateData", key: pageIndexKey, value: currentPageIndex - 1}
    ]);
  } else if (currentSectionIndex > 0) {
    // Go to last page of previous section
    int prevSectionLastPageIndex = resolvedPages(resolvedSections[currentSectionIndex - 1]).length - 1;
    cubit?.invokeAction(action: [
      onPreviousAction,
      {actionType: "updateData", key: sectionIndexKey, value: currentSectionIndex - 1},
      {actionType: "updateData", key: pageIndexKey, value: prevSectionLastPageIndex}
    ]);
  }
}
```

### Progress calculation

```dart
double getProgress() {
  int progress = 0;
  int total = 0;
  for (int i = 0; i < resolvedSections.length; i++) {
    for (int j = 0; j < sections[i]["pages"].length; j++) {
      total++;
      if (currentSectionIndex > i || (currentSectionIndex == i && currentPageIndex > j)) {
        progress++;
      }
    }
  }
  return (progress + 1) / total;
}
```

Used to calculate `LinearProgressIndicator` value on compact layouts.

## Integration points

- **MiFactory:** Registers `MiProgressFormBuilder`.
- **MiCubit:** Provides `getData()` / `invokeAction()` for state and action dispatch.
- **MiStatelessWidgetDeprecated:** Inherits `resolve()`, `resolveParam()`, `resolveColor()`, `buildComponent()` helpers.
- **ValidateFormAction:** Built-in action for form validation; chained in Next button action.
- **Theme:** Colors resolved via `cubit.themeRepository.helper.get()`.
