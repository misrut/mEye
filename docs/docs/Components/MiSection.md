
# MiSection
The `MiSection` component is a versatile Flutter widget for structuring UI layouts into distinct sections, configurable via JSON and supporting various section types.

## Overview
`MiSection` extends `MiStatelessWidget` (defined in `MiStatelessWidget.dart`), the base class for mEye Framework components, and serves as a container to organize and structure content within your application's UI. It allows developers to define different types of sections, such as button sections, line sections, list sections, text matrix sections, and collapsible sections, all through a flexible JSON configuration. This component is designed to be highly reusable and adaptable, enabling the creation of complex layouts from simple JSON definitions within the mEye Framework.

**Component Name:** `section`

This component is identified in your JSON configurations using the `component` key set to `section`.

## Parameters
| Parameter Key | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|---|---|---|---|---|---|---|
| `sectionConfig` | `Map` | `Map` | **Section Configuration:** A JSON object that defines the structure and content of the section. This parameter is crucial for determining the type of section to be rendered and its specific properties. It uses the `sectionType` key to specify the type of section (e.g., 'button', 'list', 'line', 'textMatrix', 'collapsible') and includes configurations specific to that section type. Refer to the "Notes" section for details on available section types and their configurations. | None (renders as empty `SizedBox` if missing or invalid) | Yes | No |
| `color` | `String` | `Color` | The background color of the section container. Can be a color name or hex code. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart`)** | Theme default color | Yes | No |
| `width` | `num` (Number) | `double` | The width of the section container. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart`)** | None (Intrinsic width) | Yes | No |
| `height` | `num` (Number) | `double` | The height of the section container. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart`)** | None (Intrinsic height) | Yes | No |
| `padding` | `List<num>` | `EdgeInsets` | Padding to be applied inside the section container. Expects a list of numbers representing padding values (e.g., `[left, top, right, bottom]` or `[horizontal, vertical]` or `[all]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart`)** | None | Yes | No |
| `margin` | `List<num>` | `EdgeInsets` | Margin to be applied outside the section container. Expects a list of numbers representing margin values (e.g., `[left, top, right, bottom]` or `[horizontal, vertical]` or `[all]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart`)** | None | Yes | No |
| `alignment` | `String` | `AlignmentGeometry` | How the section should be aligned within its allocated space. Accepts alignment keywords like 'topLeft', 'center', 'bottomRight', etc. Refer to Flutter's `Alignment` documentation. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart`)** | Defaults to `topLeft` | Yes | No |

**Note:**
- **Section Configuration (`sectionConfig`) is Key:** The `sectionConfig` parameter is central to the `MiSection` component. It dictates the type of section and its content. The `sectionType` within `sectionConfig` determines how the section is rendered.
- **Available `sectionType` Values:**
    - **`button`:**  Renders a section that typically includes two lines of text and an optional button on the right side. Useful for actionable items within a section. The `sectionConfig` for `sectionType: 'button'` can include:
        - `line1`: (String or JSON) -  The primary text line, can be a simple string or a JSON configuration for a `MiText` component.
        - `line2`: (String or JSON) - The secondary text line, can be a simple string or a JSON configuration for a `MiText` component.
        - `image`: (String) - URL for an image to be displayed to the left of the text lines.
        - `imageSize`: (num) - Size of the image.
        - `button`: (JSON) - JSON configuration for a `MiButton` component to be displayed on the right.
    - **`line`:** Renders a single line of text. The `sectionConfig` for `sectionType: 'line'` can include:
        - `line`: (String or JSON) - The text content for the line, can be a simple string or a JSON configuration for a `MiText` component.
    - **`list`:** Renders a section that displays a list of items. Useful for displaying data lists. The `sectionConfig` for `sectionType: 'list'` can include:
        - `title`: (String) - Title for the list section.
        - `listKey`: (String) - Key to access a list of data from the application state. Refer to `Key` for state variable access.
        - `childComponent`: (JSON) - Optional JSON configuration for a component to be rendered for each item in the list, overriding `line1`, `line2` and `rightText`.
        - `line1`: (String) - Text line for each list item.
        - `line2`: (String) - Secondary text line for each list item.
        - `rightText`: (String) - Text to be displayed on the right side of each list item.
        - `spacing`: (num) - Vertical spacing between list items.
        - `titleSpacing`: (num) - Vertical spacing below the section title.
    - **`textMatrix`:** Renders a horizontal arrangement of text items. The `sectionConfig` for `sectionType: 'textMatrix'` can include:
        - `array`: (List\<String\>) - List of text strings to be displayed in a row. Key to access a list of strings from the application state. Refer to `Key` for state variable access.
        - `size`: (num) - Default font size for text items.
        - `weight`: (num) - Default font weight for text items.
        - `color`: (String) - Default text color for text items.
    - **`collapsible`:** Renders a section that can be collapsed or expanded to show or hide nested sections. The `sectionConfig` for `sectionType: 'collapsible'` can include:
        - `sections`: (List\<Map\>) - A list of nested `sectionConfig` objects that will be shown or hidden when the collapsible section is toggled.
        - `pin`: (bool) - If `true` for a nested section within a collapsible section, it will always be visible even when the parent collapsible section is collapsed. Defaults to `true`.
- **Component Nesting:**  Within `sectionConfig`, you can directly include configurations for other components (e.g., `MiText`, `MiButton`, `MiImage`) to build complex section layouts.
- **Helper Classes:** `DoubleHelper.get`, `EdgeInsetsHelper.get`, and `AlignmentHelper.get` are used internally to assist in converting JSON values to the correct Flutter types for `width`, `height`, `padding`, `margin`, and `alignment` respectively within the mEye Framework. These helper classes ensure proper data type conversion from JSON configurations.
- **Inherited Parameters:**  `color`, `alignment`, `width`, `height`, `padding`, and `margin` are inherited parameters from `MiStatelessWidget` and allow for styling and layout control of the `MiSection` component itself, providing consistent styling and positioning within the mEye Framework. Refer to `MiStatelessWidget` documentation for more details on these inherited parameters.
- **Framework Context Summary:** The `MiSection` component is a building block within the mEye Framework, promoting modularity and reusability in UI development. By configuring sections via JSON, developers can rapidly assemble complex and dynamic user interfaces, leveraging the framework's component-based architecture and declarative approach to UI definition.

## Example JSON Configurations

**Example 1: Button Section with Two Lines and a Button**
```json
{
  "component": "section",
  "sectionConfig": {
    "sectionType": "button",
    "line1": "Actionable Item",
    "line2": "Details about the item",
    "button": {
      "component": "button",
      "label": "Do Action",
      "action": {
        "actionType": "performAction",
        "actionName": "itemAction"
      }
    }
  }
}
```

**Explanation of Example 1:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionConfig` - Defines the configuration for the section.
    - `sectionType: "button"` - Specifies that this is a button section. See "Notes" for details on `sectionType: 'button'`.
    - `line1: "Actionable Item"` - Sets the primary text line to "Actionable Item".
    - `line2: "Details about the item"` - Sets the secondary text line to "Details about the item".
    - `button` - Defines a button to be placed on the right side of the section.
        - `component: "button"` - Configures a `MiButton` component.
        - `label: "Do Action"` - Sets the button's label to "Do Action".
        - `action` - Defines the action to be performed when the button is tapped.
            - `actionType: "performAction"` - Specifies the action type as "performAction".
            - `actionName: "itemAction"` - Sets the action name to "itemAction".

**Example 2: List Section with Title and List Items from State**
```json
{
  "component": "section",
  "sectionConfig": {
    "sectionType": "list",
    "title": "Item List",
    "listKey": "${itemList}",
    "line1": "${ITEM.name}",
    "line2": "${ITEM.description}"
  }
}
```

**Explanation of Example 2:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionConfig` - Defines the configuration for the section.
    - `sectionType: "list"` - Specifies that this is a list section. See "Notes" for details on `sectionType: 'list'`.
    - `title: "Item List"` - Sets the title of the list section to "Item List".
    - `listKey: "${itemList}"` - Specifies that the list data should be retrieved from the state variable `itemList`. Refer to `Key` for state variable access.
    - `line1: "${ITEM.name}"` - Defines the primary text line for each list item, using the `name` property of each item in the `itemList`. Refer to `Key` for state variable access.
    - `line2: "${ITEM.description}"` - Defines the secondary text line for each list item, using the `description` property of each item in the `itemList`. Refer to `Key` for state variable access.

**Example 3: Text Matrix Section**
```json
{
  "component": "section",
  "sectionConfig": {
    "sectionType": "textMatrix",
    "array": ["Option A", "Option B", "Option C"],
    "size": 20,
    "weight": 600,
    "color": "accent"
  }
}
```

**Explanation of Example 3:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionConfig` - Defines the configuration for the section.
    - `sectionType: "textMatrix"` - Specifies that this is a text matrix section. See "Notes" for details on `sectionType: 'textMatrix'`.
    - `array: ["Option A", "Option B", "Option C"]` - Defines the array of text strings to be displayed in the text matrix.
    - `size: 20` - Sets the default font size for the text items to 20.
    - `weight: 600` - Sets the default font weight for the text items to semi-bold (600).
    - `color: "accent"` - Sets the default text color for the text items to the theme's accent color.

**Example 4: Collapsible Section with Nested Button and Text Matrix Sections**
```json
{
  "component": "section",
  "sectionConfig": {
    "sectionType": "collapsible",
    "sections": [
      {
        "sectionType": "button",
        "line1": "Collapsible Section Header",
        "line2": "Click to expand/collapse",
        "pin": true
      },
      {
        "sectionType": "textMatrix",
        "array": ["Detail 1", "Detail 2", "Detail 3"],
        "pin": false
      }
    ]
  }
}
```

**Explanation of Example 4:**
- `component: "section"` - Identifies this configuration as a `MiSection` component.
- `sectionConfig` - Defines the configuration for the section.
    - `sectionType: "collapsible"` - Specifies that this is a collapsible section. See "Notes" for details on `sectionType: 'collapsible'`.
    - `sections` - Defines the nested sections within the collapsible section.
        - First nested section:
            - `sectionType: "button"` - A button section acting as the header.
            - `line1: "Collapsible Section Header"` - Header text.
            - `line2: "Click to expand/collapse"` - Sub-header text.
            - `pin: true` - This section will always be visible.
        - Second nested section:
            - `sectionType: "textMatrix"` - A text matrix section containing details.
            - `array: ["Detail 1", "Detail 2", "Detail 3"]` - Text items for the matrix.
            - `pin: false` - This section will be hidden when collapsed and visible when expanded.
