
# MiSection - 2
The `MiSection` component is a versatile Flutter widget for structuring content sections within mEye Framework UIs, configurable via JSON and supporting various section types.

## Overview
`MiSection` is a fundamental building block in the mEye Framework for organizing UI content into logical sections. Configured primarily through JSON, it supports different `sectionType` values to render various content layouts such as button rows, lists, text matrices, and collapsible areas.  It can also directly embed other mEye Framework components. This component enhances UI modularity and maintainability by allowing developers to define reusable and structured content blocks within their applications. As a `MiStatelessWidget`, it inherits core styling and layout parameters from the base component class of the mEye Framework.

**Component Name:** `section`

This component is identified in your JSON configurations using the `component` key set to `section`.

## Parameters
| Parameter Key | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|---|---|---|---|---|---|---|
| `sectionType` | `String` | `String` | **Section Type:** Specifies the type of section to render. Valid values are: `"button"`, `"line"`, `"list"`, `"textMatrix"`, and `"collapsible"`.  If not specified, or if the JSON contains a `"component"` key at the same level, it defaults to rendering a generic component.  See "Notes" section and "Example JSON Configurations" for details on each `sectionType`. | None (defaults to generic component rendering if `"component"` key is present, otherwise renders as empty `SizedBox`) | Yes | No |
| `sectionConfig` | `Map` | `Map` | **[Deprecated] Section Configuration:**  **This parameter is deprecated and should not be used.**  Historically, this was intended to hold the section's configuration.  **Instead, configure section properties (`sectionType`, `line1`, `button`, `listKey`, etc.) directly at the same level as the `"component": "section"` key in your JSON.**  Refer to architect's instruction in the documentation context. | None | Yes | No |
| `line1` | `String`, `Map`, or `dynamic` | `String` or `Widget` | **Line 1 Content:**  For `"button"` and `"list"` `sectionType`s, this defines the primary content line. It can be a `String` for simple text, or a nested JSON configuration for a `MiText` component or another `MiSection` for richer content. For `"button"` sections, if a `String`, it's used as the first line of text; if a `Map`, it's built as a nested component. For `"list"` sections, it represents the `line1` for each list item and supports state variable resolution within list item context. For `"line"` section type, it defines the content of the line. | None | Yes | Yes |
| `line2` | `String`, `Map`, or `dynamic` | `String` or `Widget` | **Line 2 Content:** For `"button"` and `"list"` `sectionType`s, this defines the secondary content line, typically displayed below `line1`. Similar to `line1`, it can be a `String` or a nested JSON configuration for a `MiText` component or another `MiSection`. For `"button"` sections, if a `String`, it's used as the second line of text; if a `Map`, it's built as a nested component. For `"list"` sections, it represents the `line2` for each list item and supports state variable resolution within list item context. | None | Yes | Yes |
| `button` | `Map` | `Widget` | **Button Configuration (for "button" sectionType):**  A JSON configuration for a `MiButton` component to be displayed on the right side of a `"button"` section. Defines an interactive button within the section. | None | Yes | Yes |
| `image` | `String` | `String` | **Image URL (for "button" sectionType):** URL for an image to be displayed at the beginning of a `"button"` section, to the left of `line1` and `line2`. Uses `MiNetworkImage` to render the image. | None | Yes | Yes |
| `imageSize` | `num` | `double` | **Image Size (for "button" sectionType):** Size (both width and height) of the image displayed in a `"button"` section. Converted from JSON `num` to Flutter `double` using `DoubleHelper.get` (defined in `DoubleHelper.dart` Framework Context File). | `32.0` | Yes | No |
| `listKey` | `String` | `List` | **List Data Key (for "list" sectionType):** Key to resolve a `List` from the application state. This `List` will be used to generate the items in a `"list"` section. Refer to `Key` concept in "Notes". | None | Yes | No |
| `title` | `String` | `String` | **List Title (for "list" sectionType):** Title text for a `"list"` section, displayed above the list items. Supports state variable resolution. | None | Yes | No |
| `spacing` | `num` | `double` | **List Item Spacing (for "list" sectionType):** Vertical spacing between items in a `"list"` section. Converted from JSON `num` to Flutter `double` using `DoubleHelper.get` (defined in `DoubleHelper.dart` Framework Context File). | `8.0` | Yes | No |
| `titleSpacing` | `num` | `double` | **List Title Spacing (for "list" sectionType):** Vertical spacing below the title of a `"list"` section. Converted from JSON `num` to Flutter `double` using `DoubleHelper.get` (defined in `DoubleHelper.dart` Framework Context File). | `8.0` | Yes | No |
| `childComponent` | `Map` | `Widget` | **Child Component Configuration (for "list" sectionType):** A JSON configuration for a component to be built and rendered for each item in the `"list"`. If provided, this overrides the default `line1`, `line2`, and `rightText` rendering for list items, allowing for custom item layouts. | None | Yes | Yes |
| `rightText` | `String` | `String` | **Right Text (for "list" sectionType):** Text to be displayed on the right side of each item in a `"list"` section. Supports state variable resolution within list item context. | None | Yes | No |
| `array` | `String` | `List` | **Text Matrix Data Key (for "textMatrix" sectionType):** Key to resolve a `List` of text items (String or Maps) from the application state for a `"textMatrix"` section. Refer to `Key` concept in "Notes". | None | Yes | No |
| `size` | `num` | `double` | **Text Matrix Item Size (for "textMatrix" sectionType):** Default font size for text items in a `"textMatrix"` section. Converted from JSON `num` to Flutter `double` using `DoubleHelper.get` (defined in `DoubleHelper.dart` Framework Context File). | `16.0` | Yes | No |
| `weight` | `num` | `FontWeight` | **Text Matrix Item Weight (for "textMatrix" sectionType):** Default font weight for text items in a `"textMatrix"` section. Accepts integer values which are converted to `FontWeight` enum values using `FontWeightHelper.get` (defined in `FontWeightHelper.dart` Framework Context File). | `400` | Yes | No |
| `color` | `String` | `Color` | **Text Matrix Item Color (for "textMatrix" sectionType):** Default text color for items in a `"textMatrix"` section. Can be a color name or hex code. | `"onSurface"` | Yes | No |
| `sections` | `List<Map>` | `List<Widget>` | **Nested Sections (for "collapsible" sectionType):** A list of nested `MiSection` configurations that will be displayed within a collapsible section. Enables creating hierarchical and expandable content structures. | None | Yes | Yes |
| `defaults` | `Map` | `Map` | **Default Configuration:** A map of default configurations that can be applied to child components within the section. This is used internally for setting default styles in certain section types. | None | Yes | No |
| `line` | `dynamic` | `Widget` | **Line Content (for "line" sectionType):** Defines the content to be displayed in a `"line"` section. Can be a `String` (rendered as `MiText`) or a nested component configuration. | None | Yes | Yes |
| `component` | `String` | `Widget` | **Generic Component:** If `sectionType` is not specified, and a `"component"` key is present at the same level, `MiSection` will act as a wrapper and build the specified component directly. This allows embedding any mEye Framework component within a section structure. | None | Yes | Yes |
| `color` | `String` | `Color` | The background color of the section. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Theme default color | Yes | No |
| `width` | `num` (Number) | `double` | The width of the section. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** |  None (Intrinsic width) | Yes | No |
| `height` | `num` (Number) | `double` | The height of the section. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic height) | Yes | No |
| `padding` | `List<num>` | `EdgeInsets` | Padding to be applied around the section. Expects a list of numbers representing padding values (e.g., `[left, top, right, bottom]` or `[horizontal, vertical]` or `[all]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `margin` | `List<num>` | `EdgeInsets` | Margin to be applied around the section. Expects a list of numbers representing margin values (e.g., `[left, top, right, bottom]` or `[horizontal, vertical]` or `[all]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `alignment` | `String` | `AlignmentGeometry` | How the section should be aligned within its allocated space. Accepts alignment keywords like 'topLeft', 'center', 'bottomRight', etc. Refer to Flutter's `Alignment` documentation. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Defaults to `topLeft` | Yes | No |

**Note:**
- **Section Types:** The `MiSection` component is highly versatile due to its `sectionType` parameter. Understanding the different section types is crucial for using `MiSection` effectively.
    - **`button`:** Creates a row layout suitable for displaying information with an optional interactive button on the right. Ideal for list items with actions or detailed information entries.
    - **`line`:**  Renders a single line of content. Useful for separators or simple text displays within a sectioned layout.
    - **`list`:**  Generates a vertically arranged list of items. Designed to display data from a list resolved from application state using `listKey`. Each list item can have a `line1`, `line2`, and `rightText`, or be completely customized using `childComponent`.
    - **`textMatrix`:** Arranges text items in a horizontal row, useful for displaying categories or status indicators. Data for the matrix is resolved from application state via the `array` parameter.
    - **`collapsible`:**  Creates a section that can be expanded or collapsed. Contains nested sections defined in the `sections` parameter, allowing for hierarchical content organization.
    - **Generic Component Rendering:** If `sectionType` is omitted, and a `"component"` key is provided, `MiSection` will directly render the specified component. This allows `MiSection` to act as a flexible container for any mEye Framework component.
- **Deprecated `sectionConfig` Parameter:** The `sectionConfig` parameter is deprecated. **Do not use `sectionConfig`.**  Configure section properties directly within the main JSON object for the `MiSection` component.  This is essential for correct JSON structure and component functionality.
- **Inherited Parameters:**  `color`, `alignment`, `width`, `height`, `padding`, and `margin` are inherited parameters from `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File) and provide fundamental styling and layout control for `MiSection` components within the mEye Framework. **Refer to `MiStatelessWidget.dart` for details on these inherited parameters and their general usage within the mEye Framework.**
- **Keys and State Variables:** Parameters like `listKey` and `array` expect keys that are used to resolve data from the application state. These keys are typically enclosed in `${}` (e.g., `${DATA_KEY}`).  **Refer to `Key` concept within the mEye Framework's documentation for more details on state variable resolution and data binding.**
- **Helper Classes:** `DoubleHelper.get`, `EdgeInsetsHelper.get`, and `AlignmentHelper.get` are used internally to convert JSON values to the appropriate Flutter types for size, padding, margin, and alignment parameters respectively within the mEye Framework. **These helper classes are defined in Framework Context Files like `DoubleHelper.dart`, `EdgeInsetsHelper.dart`, and `AlignmentHelper.dart`, and ensure proper type conversion from JSON configuration to Flutter widget properties. Refer to these files for implementation details within the mEye Framework.**
- **Component Composition:**  `MiSection` demonstrates the component-based architecture of the mEye Framework by allowing nested components within its configurations. For example, `line1`, `line2`, and `button` parameters can accept JSON configurations for other components like `MiText` or `MiButton`, enabling the creation of complex UI structures from simpler building blocks.

## Example JSON Configurations

**Example 1: Button Section with Text Lines and a Button**
```json
{
    "component": "section",
    "sectionType": "button",
    "line1": "Order Details",
    "line2": "View details of this specific order",
    "button": {
        "component": "button",
        "label": "View",
        "type": "outlined",
        "action": {
            "actionType": "navigateToOrderDetails",
            "orderId": "${orderId}"
        }
    }
}
```

**Explanation of Example 1:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionType: "button"` - Specifies that this section should be rendered as a button section, using the `_buildButtonSection` method internally.
- `line1: "Order Details"` - Sets the primary text line to "Order Details". This string will be displayed prominently in the button section. See "line1" parameter description in the table for details.
- `line2: "View details of this specific order"` - Sets the secondary text line, providing a description below "Order Details".  See "line2" parameter description in the table for details.
- `button` - Configures a `MiButton` component to be placed on the right side of the section.
    - `component: "button"` -  Nested component configuration specifies a `MiButton`.
    - `label: "View"` - Sets the button's label to "View". See `MiButton` documentation for label parameter details.
    - `type: "outlined"` - Sets the button's visual type to "outlined". See `MiButton` documentation for type parameter details.
    - `action` - Defines the action to be executed when the button is tapped.
        - `actionType: "navigateToOrderDetails"` - Specifies an action type, likely handled by the mEye Framework's action system, to navigate to order details. See `MiButton` documentation and mEye Framework's action system documentation for details.
        - `orderId: "${orderId}"` - Passes an `orderId` parameter to the action. The value `${orderId}` indicates state variable resolution; the `orderId` will be fetched from the application state. Refer to `Key` concept in "Notes" and mEye Framework's state management documentation.

**Example 2: List Section with Title and List Items**
```json
{
    "component": "section",
    "sectionType": "list",
    "title": "Product Categories",
    "listKey": "${productCategories}",
    "line1": "${ITEM.categoryName}",
    "rightText": "${ITEM.productCount}",
    "spacing": 12,
    "titleSpacing": 16
}
```

**Explanation of Example 2:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionType: "list"` - Specifies rendering as a list section, using the `_buildListSection` method internally.
- `title: "Product Categories"` - Sets the title of the list section to "Product Categories". See "title" parameter description in the table for details.
- `listKey: "${productCategories}"` -  Specifies that the list data should be resolved from the application state using the key `productCategories`.  Refer to `Key` concept in "Notes" and mEye Framework's state management documentation.
- `line1: "${ITEM.categoryName}"` - Defines the primary text for each list item to be resolved from the `categoryName` property of each item in the `productCategories` list. `${ITEM}` indicates that the resolution happens within the context of each list item. See "line1" parameter description in the table for details and `Key` concept in "Notes".
- `rightText: "${ITEM.productCount}"` - Defines text to be displayed on the right side of each list item, resolved from the `productCount` property of each list item. See "rightText" parameter description in the table for details and `Key` concept in "Notes".
- `spacing: 12` - Sets the vertical spacing between list items to `12.0`. See "spacing" parameter description in the table and `DoubleHelper.dart` (Framework Context File) for details on numeric value handling.
- `titleSpacing: 16` - Sets the vertical spacing below the section title to `16.0`. See "titleSpacing" parameter description in the table and `DoubleHelper.dart` (Framework Context File) for details on numeric value handling.

**Example 3: Text Matrix Section**
```json
{
    "component": "section",
    "sectionType": "textMatrix",
    "array": "${statusLabels}",
    "size": 20,
    "weight": 600,
    "color": "accent"
}
```

**Explanation of Example 3:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionType: "textMatrix"` - Specifies rendering as a text matrix section, using the `_buildTextMatrixSection` method internally.
- `array: "${statusLabels}"` - Specifies that the array of text items should be resolved from the application state using the key `statusLabels`. Refer to `Key` concept in "Notes" and mEye Framework's state management documentation.
- `size: 20` - Sets the default font size for text items in the matrix to `20.0`. See "size" parameter description in the table and `DoubleHelper.dart` (Framework Context File) for details on numeric value handling.
- `weight: 600` - Sets the default font weight for text items to semi-bold (integer value `600`). See "weight" parameter description in the table and `FontWeightHelper.dart` (Framework Context File) for details on weight value handling.
- `color: "accent"` - Sets the default text color for items to the theme's "accent" color. See "color" parameter description in the table.

**Example 4: Collapsible Section with Nested Sections**
```json
{
    "component": "section",
    "sectionType": "collapsible",
    "sections": [
        {
            "sectionType": "button",
            "line1": "Basic Information",
            "pin": true
        },
        {
            "sectionType": "list",
            "title": "Detailed Attributes",
            "listKey": "${detailAttributes}",
            "line1": "${ITEM.attributeName}",
            "line2": "${ITEM.attributeValue}",
            "pin": false
        }
    ]
}
```

**Explanation of Example 4:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionType: "collapsible"` - Specifies rendering as a collapsible section, using the `_buildCollapsibleSection` method internally.
- `sections` - Defines a list of nested sections within this collapsible section.
    - First nested section: `sectionType: "button"`, `line1: "Basic Information"`, `pin: true`. This is a button section that will be visible even when the collapsible section is collapsed due to `pin: true`.
    - Second nested section: `sectionType: "list"`, `title: "Detailed Attributes"`, `listKey: "${detailAttributes}"`, `line1`, `line2`, `pin: false`. This list section will be hidden when the collapsible section is initially collapsed and will appear when expanded, due to `pin: false`.
- The structure demonstrates nested `MiSection` configurations for creating expandable content areas.

**Example 5: Generic Component Section (MiText)**
```json
{
    "component": "section",
    "component": "text",
    "text": "This is a text section wrapped in MiSection for styling.",
    "padding": [16],
    "margin": [8],
    "color": "lightGrey"
}
```

**Explanation of Example 5:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `component: "text"` -  **Note the second "component" key**. Because `sectionType` is not specified, and a `"component"` key is present, `MiSection` will directly render a `MiText` component.
- `text: "This is a text section..."` - Configuration for the nested `MiText` component, setting its text content. See `MiText` documentation for details.
- `padding: [16]`, `margin: [8]`, `color: "lightGrey"` - Styling parameters applied to the `MiSection` container, which will affect the appearance of the nested `MiText` component due to inheritance of layout properties.  See inherited parameters documentation and `MiStatelessWidget.dart` (Framework Context File) for details.

These examples demonstrate the versatility of `MiSection` and how different `sectionType` values and nested component configurations can be used to create structured and dynamic UI layouts within the mEye Framework. For advanced use cases and further customization options, explore the documentation for related components like `MiButton`, `MiText`, `MiLargeCard`, and the general mEye Framework architecture.
