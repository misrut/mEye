# Input & Picker Components

Form-input and picker widgets for JSON-driven layouts, several backed by their own cubit for managing interactive state. Most support label positioning (inline, top, hide), custom styling (borders, fills, rounded corners), and validation with regex. All emit updateData actions on user interaction unless a custom onChangedAction is provided.

## MiDatePicker

Shows a date picker dialog on tap; stores result as ISO date string (YYYY-MM-DD).

**Location:** `lib/src/core/uiComponents/MiDatePicker/`

**JSON key:** `"component": "datePicker"`

- `value` — state key to store/read selected date (ISO string)
- `format` — date locale format (`"dd/MM/yyyy"`, `"M/d/yyyy"`, `"yyyy/MM/dd"`)
- `dateDisplayFormat` — display format in TextField (default: `"dd-MM-yyyy"`)
- `label`, `labelBehavior` — field label ("inline", "top", "hide")
- `isRequired`, `validationRegex`, `validationMessage` — validation rules
- `fillColor`, `borderColor`, `focusBorderColor`, `borderRadius` — styling
- `onChangedAction` — optional action triggered after date picked
- **Gotcha:** picker uses native Flutter showDatePicker; range hardcoded to 1900–2030

## MiTimePicker

Shows a time picker dialog on tap; stores result as HH:MM:SS (24-hour ISO format).

**Location:** `lib/src/core/uiComponents/MiTimePicker/`

**JSON key:** `"component": "timePicker"` (deprecated architecture, uses ParamDeprecated)

- `value` — state key for time (HH:MM:SS string)
- `format` — `"12hr"` or `"24hr"` (default: `"12hr"`); display format only, stored as 24-hour
- `label`, `labelBehavior` — field label
- `isRequired`, `validationRegex`, `validationMessage` — validation
- `fillColor`, `borderColor`, `focusBorderColor`, `borderRadius` — styling
- `onChangedAction` — fired after time selected
- **Gotcha:** stores 24-hour ISO (HH:MM:SS), but displayformat param controls UI; 12hr format shown with AM/PM

## MiDropdown

Searchable single or multi-select dropdown with API support and optional prefix widget per item.

**Location:** `lib/src/core/uiComponents/MiDropdown/`

**JSON key:** `"component": "dropdown"`

- `value` — state key for selected value(s); list for multi-select, scalar for single
- `items` — list of options; auto-wraps scalars or uses `itemValueKey`/`itemDisplayKey` for maps
- `apiForItems` — action config to fetch items dynamically; overrides static `items`
- `searchable` — boolean; enable search box in dropdown
- `multiSelect` — boolean; allow multiple selections
- `itemValueKey`, `itemDisplayKey` — map field names to extract from list items
- `label`, `isRequired` — field label and required flag
- `helperText`, `helperAction`, `helperColor` — tooltip widget
- `prefixWidget` — component config rendered as prefix in dropdown items
- `onChangedAction` — custom action on selection change
- **Gotcha:** multi-select always inserts "No selection" null option unless isRequired=true; compareFn uses `valueKey` field
- **Gotcha:** when the resolved static `items` change on rebuild (e.g. a `condition` swaps dropdown configs based on another field), items reload and a single-select `value` no longer in the list is reset to null. `apiForItems` is not re-fetched on rebuild

## MiRadio

Single radio button in a group; updates root state on selection.

**Location:** `lib/src/core/uiComponents/MiRadio/`

**JSON key:** `"component": "radio"`

- `value` — this radio's value (scalar)
- `groupValue` — state key (in root data) tracking the group's selected value
- `color` — active/checked color (theme key or Color)
- **Gotcha:** updates `groupValue` in **root data** (keyInRoot: true), not widget args; auto-wraps in 40x40 SizedBox

## MiSlider

Horizontal slider with divisions and label; emits updateData on every drag.

**Location:** `lib/src/core/uiComponents/MiSlider/`

**JSON key:** `"component": "slider"`

- `value` — state key for current slider value (number)
- `min`, `max` — range bounds (default: 0–100)
- `divisions` — number of discrete steps (default: 10); label shows current value
- **Gotcha:** onChange fires repeatedly during drag (not just on release); no onChangedAction param, only updateData to state key

## MiToggleSwitch

Boolean toggle switch with optional custom true/false values and label.

**Location:** `lib/src/core/uiComponents/MiToggleSwitch/`

**JSON key:** `"component": "toggleButton"`

- `value` — state key for toggle value (bool or custom)
- `defaultBoolState` — initial value (bool) if not set in state
- `trueValue`, `falseValue` — custom values to store instead of true/false (e.g., "yes"/"no")
- `label` — text label (shown below or in tile mode)
- `tile` — boolean; render as horizontal row (label + spacer + toggle) instead of vertical column
- `activeColor`, `inactiveColor` — on/off switch colors
- `helperText`, `helperAction`, `helperColor`, `showHelper` — optional tooltip
- `action` — custom action triggered on toggle (separate from updateData)
- **Gotcha:** automatically initializes state if null; if trueValue/falseValue set, always stores custom value (not bool)

## MiTextFormField

Multi-line/single-line text input with validation, type coercion, and custom styling.

**Location:** `lib/src/core/uiComponents/MiTextFormField/`

**JSON key:** `"component": "textField"`

- `value` — state key for text value (stores converted type if valueType set)
- `valueType` — coerce to `"int"` or `"double"` on input; shows type-validation error if parse fails
- `label`, `labelBehavior` — field label ("inline", "top", "hide")
- `isRequired`, `validationRegex`, `validationMessage` — validation rules (regex validated only if value non-empty)
- `maxLines`, `maxLength` — 1 for single-line (default); null for unlimited
- `fillColor`, `borderColor`, `focusBorderColor`, `borderRadius`, `borderWidth` — styling
- `onChangedAction` — optional action; only fires if validation passes (if set)
- `helperText`, `helperAction`, `helperColor` — tooltip widget
- `contentPadding`, `isDense` — inner spacing
- `controllerKey` — (param defined but not used in constructor)
- **Gotcha:** empty string auto-converts to null; valueType coercion happens on onChange; auto-validates on user interaction if onChangedAction set
- **Controller follows the data:** the field keeps one controller per `value` key (plus the list-row path) for the life of the page. On every build the controller is set to the bound value if that value changed since the previous build (`MiCubit.syncTextFieldController`, rules in `TextFieldSync`). So a bottom sheet reopened for another record, or a reset by `updateData`, shows the current text with no extra action. While the data is unchanged the controller wins, so typing is never overwritten (a number field keeps `1.` or `1.50` while the data holds `1.0` / `1.5`). A field given its own `controller` is not synced.

## MiRichTextEditor

WYSIWYG rich-text editor (fleather) whose bound value is a **Markdown string**. Toolbar: bold, italic, `###` heading, bulleted list, numbered list, link, undo/redo.

**Location:** `lib/src/core/uiComponents/MiRichTextEditor/`

**JSON key:** `"component": "richTextEditor"`

- `value` — state key for the Markdown string (written on every edit; empty document → `null`)
- `label` — label shown above the editor
- `isRequired` — fails `validateForm` when the document is empty
- `enabled` — `false` makes it read-only and hides the toolbar
- `editorHeight` — editing area height (default 220)
- `onChangedAction` — optional action run after each edit
- Stored Markdown subset (`RichTextMarkdown.dart`): paragraphs, `**bold**`, `_italic_` (`*italic*` is read too), `###` headings, `-` / `1.` lists, `[text](url)` links. Anything else the editor can hold (underline, code, quotes, other heading levels, embeds) is reduced to that subset when saving.
- **Gotcha:** reloads its document only when the bound value changes to something it did not write itself (e.g. a list row was removed), so fast typing never resets the cursor (`RichTextValueSync.dart`).
- **Gotcha:** fleather is capped below 1.27 in `pubspec.yaml` until Flutter is upgraded past 3.41 (1.27+ needs `TextInputStyle`).

```json
{
  "component": "richTextEditor",
  "label": "About this product",
  "value": "${sectionData.content}",
  "isRequired": true
}
```

## MiTextFieldWithSuggestions

Text input with camera/gallery picker, image upload, suggestion chips, and optional mic button.

**Location:** `lib/src/core/uiComponents/MiTextFieldWithSuggestions/`

**JSON key:** `"component": "textFieldWithSuggestions"`

- `textFieldValue` — state key for text
- `label` — placeholder text (default: "Ask me anything, search!")
- `suggestions` — list of `{label, action}` maps rendered as styled chips below field
- `micButton` — optional Widget param; shown when text field empty
- `action` — action invoked when send button tapped
- `cameraConfig` — map of upload settings: `uploadedImagesPath`, `imagePath`, `folderPath`, `fileName`, `signedUrlApi`, `maxUploadSize` (KB), `allowedExtensions`, `allowMultiple`, `public`
- Camera button always shows if cameraConfig present; send button shows only when text entered
- Images rendered as 80x80 thumbnails with upload progress spinner and delete button
- **Gotcha:** image upload requires signedUrlApi and runs via ImageUploadUtil; ProImageEditor opens for each image; images stored in temporary _UPLOADED_IMAGES state key

## MiSearchField

Text field wrapper that filters a list in state as you type.

**Location:** `lib/src/core/uiComponents/MiSearchField/`

**JSON key:** `"component": "searchField"`

- `label` — placeholder (default: "Search")
- `listKey` — state key of list to search in
- `props` — list of field names to search within each item
- `nestedListKey` — optional nested list field name (for searching sub-lists)
- `nestedProps` — field names to search in nested items
- `fillColor`, `borderColor`, `borderRadius` — styling (delegates to MiTextFormField)
- onChange triggers cubit.searchInList(), filtering items by matching props and storing result back to state
- **Gotcha:** wraps MiTextFormField; onChanged callback calls cubit.searchInList(); no custom onChangedAction param

## MiSelectFromListButton

Opens a full-page picker modal to select multiple items from a list or API.

**Location:** `lib/src/core/uiComponents/MiSelectFromListButton/` (includes MiSelectFromListCubit, MiSelectFromListPage)

**JSON key:** `"component": "selectFromListButton"` (if a builder exists)

- `selectedItems` — state key for currently selected items (list of maps)
- `pageTitle` — modal title
- `pageItemName` — singular item name (e.g., "Product")
- `pageItemsApi` — action config to fetch items; `itemList` overrides if both set
- `pageItemsId`, `pageItemsQuantity` — map keys for item ID and quantity fields
- `pageItemSearchProps` — list of field names for search
- `pageItemCardLine1`, `pageItemCardLine2` — which fields to show on each item card
- `pageSaveApi` — optional action to save selection server-side; if provided, skips pop-action
- `pagePopAction` — optional action to run after modal pops (e.g., refresh)
- `button` — optional custom widget for button; default shows "N item(s) selected"
- `isRequired` — flag (rendered but unused)
- **Gotcha:** pageSaveApi triggers cubit.invokeAction("refresh") if present, bypassing pagePopAction; uses cast<Map>() on result, so expect list of maps

## MiImagePicker

Upload images/videos with optional editing, compression, tagging, and local preview.

**Location:** `lib/src/core/uiComponents/MiImagePicker/` (includes MiImagePickerTagPage)

**JSON key:** `"component": "imagePicker"`

- `imagePath` — state key(s) storing list of image maps; path can be string or list
- `folderPath`, `fileName`, `signedUrlApi` — S3 upload config
- `public` — boolean; upload as public or private
- `allowMultiple` — boolean (default: true); if false, latest image only
- `maxImages` — limit on upload count (not currently enforced)
- `maxUploadSize` — max file size in KB; shows error if exceeded
- `allowedExtensions` — list of allowed file types (default: jpg/png/jpeg/webp/mp4/mov/avi/mkv)
- `label`, `description` — text shown in upload button area
- `imageTaggingKey`, `imageTaggingLabel`, `imageTaggingTextFieldLabel` — optional tag modal config
- `localPreview` — boolean (param defined, behavior unclear)
- `skipEditor` — boolean (default false); when true, picked images go straight to upload without opening ProImageEditor (use for bulk uploads)
- `compressionLevel` — string; one of `none`, `low`, `medium`, `high` (default `high`). Case-insensitive; null, unknown or unresolved values use `high`. See the level table below.
- Previews re-sync when the bound `imagePath` value is changed from outside (e.g. by updateData/listManipulator), except while an upload is in progress
- ProImageEditor opens for image formats, detected from the file name (browser paths are blob URLs). Edited images are JPEGs, held in memory on web and saved to temporary files on native platforms.
- Compression follows `compressionLevel` (table below; `ImageCompressionPreset` in `lib/src/core/utils/ImageCompressionPreset.dart` is the single source of the numbers). Web and Android/iOS/macOS attempt WebP compression at the level's quality and resize bounds. Web compresses bytes in memory and keeps the original if the result is not smaller, WebP encoding is unsupported, or compression fails. Native platforms use file-based compression; Windows/Linux, videos, and non-image documents skip it.

| Level | Compression | Quality | minWidth × minHeight | Legacy JPEG pass (native) | Camera max edge (px) |
|---|---|---|---|---|---|
| `none` | skipped (file uploaded untouched) | — | — | no | no cap |
| `low` | WebP | 90 | 1600 × 2400 | no | 3000 |
| `medium` | WebP | 80 | 1080 × 1920 | no | 2000 |
| `high` (default) | WebP | 65 | 500 × 800 | yes (JPEG quality 40 second pass) | 1000 |

The camera max edge applies only when `maxUploadSize` is not set; the picker keeps `imageQuality` 100 in that case. `high` reproduces the original behaviour exactly.

Level `none` uploads the original, so it also keeps a size ceiling: an image over 15 MB (`maxImageSizeKb` in `ImageCompressionPreset`) is rejected with the same `File too large! Max: 15.0MB` snackbar. The ceiling applies to images only; videos and documents are not affected, and a route's own `maxUploadSize` takes precedence when set. If the image editor is open, its JPEG output is uploaded as-is at `none`.
- Gallery selection explicitly loads bytes on web for `file_picker`'s `xFiles` conversion; native selection uses file paths. Cancelling the picker leaves the current images unchanged.
- **Gotcha:** non-image files (e.g., xlsx, xls, pdf, csv) and videos skip image editor and compression; non-image documents display a document icon and uppercase extension badge in preview; local files take priority for preview over S3 paths; "uploading" state removed after upload completes; mounted checks prevent setState after unmount

---

### Common Patterns

- **State key resolution:** Most components resolve `value`/`imagePath` keys via `getRawValue()` (raw key name) and `resolveParam()` (interpolated value)
- **Label behavior:** Shared across pickers: "inline" floats label over field, "top" renders label above, "hide" removes label
- **Validation:** isRequired throws "required" error; validationRegex applied if value non-empty; custom validator fallback
- **Color resolution:** All use resolveColor() with theme keys (e.g., 't1', 't4', 'accent', 'outline'); fall back to hardcoded defaults (Colors.black)
- **onChangedAction vs action:** onChangedAction fires on every value change (text, dropdown); action fires on button tap (toggle, select); both resolved from JSON map
