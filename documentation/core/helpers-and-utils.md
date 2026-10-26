# Helpers & Utilities

24 static converter and utility files in `lib/src/core/helpers/` (17) and `lib/src/core/utils/` (7). Most transform JSON-like values (strings, numbers, maps) into Flutter types.

## Alignment & Layout

String → Flutter layout enums for component configuration.

### AlignmentHelper, AxisHelper, MainAxisAlignmentHelper, CrossAxisAlignmentHelper, WrapAlignment, WrapCrossAlignmentHelper

| Helper | Input | Output |
|--------|-------|--------|
| AlignmentHelper | `'topLeft'`, `'topCenter'`, `'center'`, `'bottomRight'`, etc. | `Alignment?` |
| AxisHelper | `'horizontal'`, `'vertical'` | `Axis?` |
| MainAxisAlignmentHelper | `'start'`, `'center'`, `'spaceBetween'`, `'spaceEvenly'`, etc. | `MainAxisAlignment?` |
| CrossAxisAlignmentHelper | `'start'`, `'center'`, `'stretch'`, `'baseline'` | `CrossAxisAlignment?` |
| WrapAlignment | `'start'`, `'center'`, `'spaceBetween'`, etc. | `WrapAlignment?` |
| WrapCrossAlignmentHelper | `'start'`, `'center'`, `'end'` | `WrapCrossAlignment?` |

**Location:** `lib/src/core/helpers/*.dart`

## Text & Typography

### FontWeight, TextInputTypeHelper, TextDecorationHelper

| Helper | Input | Output |
|--------|-------|--------|
| FontWeight | 100–900 numeric weight | `FontWeight?` (w100–w900) |
| TextInputTypeHelper | `'text'`, `'email'`, `'number'`, `'phone'`, `'url'`, `'multiline'`, etc. | `TextInputType?` |
| TextDecorationHelper | String or list (`'underline'`, `'lineThrough'`, `'overline'`) | `TextDecoration?` (combines multiple) |

**Location:** `lib/src/core/helpers/*.dart`

### TextHelper

Builds MiText widgets with theme defaults applied. Extracts theme text style properties: size, weight, letter spacing, font family, line height, casing, decoration.

**Location:** `lib/src/core/helpers/TextHelper.dart`

- `get()` — resolve string or config map to MiText widget, apply defaults
- `getSizeFromStyle()`, `getWeightFromStyle()`, etc. — extract property from theme

## Color & Sizing

### ColorHelper

Resolves color strings (theme name, hex, or `'transparent'`) to Flutter `Color`. Supports hex with opacity suffix: `'#FF0000.50'` (red at 0.50 opacity).

**Location:** `lib/src/core/helpers/ColorHelper.dart`

### DoubleHelper, EdgeInsetsHelper

| Helper | Input | Output |
|--------|-------|--------|
| DoubleHelper | Any numeric | `double?` |
| EdgeInsetsHelper | List of 1, 2, or 4 numbers | `EdgeInsets?` (all, symmetric, or LTRB) |

**Location:** `lib/src/core/helpers/*.dart`

## Icon

### IconDataHelper

Maps icon name strings to Material Design icons; also retrieves custom SVG icons from theme.

**Location:** `lib/src/core/helpers/IconDataHelper.dart`

- `get()` — return Flutter `Icons.xxx` constant or null
- `getIconSvg()` — fetch custom SVG code from theme

## Widget & Cubit

### WidgetHelper

Advanced parameter resolution, component building, widget wrapping. Core engine for dynamic configuration.

**Location:** `lib/src/core/helpers/WidgetHelper.dart`

- `resolve()` — resolve values (templates, conditions, literals, nested)
- `resolveParam()` — full pipeline: extract → resolve → apply default → convert via helper → build
- `buildWidget()` — wrap child in padding, size, align
- `buildComponent()`, `resolveComponent()` — use factory to build or resolve component config

### WidgetHelperDeprecated

Older version (scheduled removal Feb 2025); avoid for new code.

**Location:** `lib/src/core/helpers/WidgetHelperDeprecated.dart`

### CubitHelper

Factory selecting cubit type by page layout or feature name.

**Location:** `lib/src/core/helpers/CubitHelper.dart`

- `get()` — inspect `uiConfig['feature']`, `['pageLayout']`, `['component']` → return GLCubit, MapCubit, ChatCubit, CartCubit, OrderingCubit, PurchaseOrderingCubit

## Data & Conditionals

### DataUtil

Template string resolution (supports `${key}` with dot notation and array indices), nested data extraction, state updates.

**Location:** `lib/src/core/utils/DataUtil.dart`

- `getValue()` — resolve template string to value, supports `'global.user'`, `'storage.xxx'`, `'root'` prefixes
- `updateValue()` — update nested data, creates intermediate maps/lists as needed
- `resolveValue()` — recursively resolve strings, lists, maps
- `combineKeys()` — combine nested context keys (used in loops)

### ConditionalsUtil

Evaluates conditional expressions (`'equalsTo'`, `'smallerThan'`, `'in'`, `'isEmpty'`, `'match'`, `'and'`, `'or'`, `'platform'`).

**Location:** `lib/src/core/utils/ConditionalsUtil.dart`

- `resolveCondition()` — evaluate condition map, return `'true'` or `'false'` branch result

## Image

### ImageFileUtil

Platform-aware file handling shared by the image picker and upload utilities.

**Location:** `lib/src/core/utils/ImageFileUtil.dart`

- `pickFiles()` — request bytes on web for `XFile` conversion, paths on native platforms
- `isImage()` — detect image formats from file names, including browser files with blob URLs
- `createEditedImage()` — keep edited JPEG bytes in memory on web or save a temporary file on native platforms
- `compressImage()` — attempt WebP compression at quality 65 using bytes on web or files on Android/iOS/macOS; retain the input on failure, and retain it on web when compression does not reduce size or the browser does not return WebP
- `supportsFileCompression` — enable file-based compression on Android/iOS/macOS

### ImagePickerUtil

Camera/gallery picker, preview widget builder, image validation.

**Location:** `lib/src/core/utils/ImagePickerUtil.dart`

- `pickImage()` — open camera or gallery picker, validate extensions and size
- `buildImage()` — image preview (native or file-type badge)
- `buildBottomPopUp()` — modal with Camera/Gallery options
- `updateImagePath()` — update cubit state with uploaded S3 paths

### ImageUploadUtil

Compress, sign, upload images to S3; multi-file support.

**Location:** `lib/src/core/utils/ImageUploadUtil.dart`

- `uploadImage()` — full pipeline: compress (JPG) → resolve folder → build path → get signed URL → upload
- `uploadLocalImages()` — batch upload
- `getSignedUrl()` — fetch AWS signed URL from API
- `uploadFileToS3()` — PUT to S3 URL with 10-minute timeout (20 min for video)
- `compressAndGetFile()` — compress JPG/JPEG to quality 40

### MimeUtil

File extension → MIME type lookup (30+ types).

**Location:** `lib/src/core/utils/MimeUtil.dart`

- `fromExtension()` — return MIME string (`'image/jpeg'`, `'application/pdf'`, etc.)

### NetworkImageUtil

Resolve relative image URLs to absolute via API base paths.

**Location:** `lib/src/core/utils/NetworkImageUtil.dart`

- `resolve()` — prepend asset base URL + path if not already absolute

## Printing

### PrintUtil

PDF generation for order invoices (receipt layout with merchant, items, totals, GST).

**Location:** `lib/src/core/utils/PrintUtil.dart`

- `printOrderInvoice()` — display PDF print preview
- Order data keys: `CUST_ORDER_ID`, `CUST_ORDER_CREATED_DATE`, `CUST_ORDER_SUBTOTAL`, `CUST_ORDER_TOTAL_DISCOUNT`, `ITEMS[]`, `CHARGE[]`
- Merchant data keys: `MERCH_NAME`, `ADDR_LN_*`, `PIN`, `MERCH_PHONE`, `MERCH_GST_DETAIL`
