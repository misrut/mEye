
# MiColumn
The `MiColumn` component is a Flutter widget for arranging child widgets vertically, configurable via JSON, with support for responsive layouts and spacing.

## Overview
`MiColumn` extends `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File) and is designed to facilitate vertical stacking of child widgets. It supports dynamic spacing between children, alignment options, and responsive layout configurations based on screen size. This component leverages the mEye Framework's declarative UI capabilities, allowing for flexible and maintainable UI designs.

**Component Name:** `column`

This component is identified in your JSON configurations using the `component` key set to `column`.

## Parameters
| Parameter Key      | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|--------------------|------------------|--------------|-------------|---------------|----------|-----------------|
| `children`         | `List`           | `List`       | A list of child widgets to be displayed in a vertical arrangement. This parameter is required and must be provided as a list of JSON configurations for the child components. If not provided, the component will render as empty. | None (renders as empty if missing) | No | Yes |
| `spacing`          | `num` (Number)   | `double`     | The vertical space between each child widget. Converted from JSON `num` to Flutter `double` using `DoubleHelper.get` (defined in `DoubleHelper.dart`). | `20.0` | Yes | No |
| `mainAxisAlignment`| `String`         | `MainAxisAlignment` | Defines how the children are aligned vertically within the column. Accepts values like `"start"`, `"center"`, `"end"`, etc. Converted using `MainAxisAlignmentHelper.get` (defined in `MainAxisAlignmentHelper.dart`). | `"start"` | Yes | No |
| `crossAxisAlignment`| `String`        | `CrossAxisAlignment` | Defines how the children are aligned horizontally within the column. Accepts values like `"start"`, `"center"`, `"end"`, etc. Converted using `CrossAxisAlignmentHelper.get` (defined in `CrossAxisAlignmentHelper.dart`). | `"start"` | Yes | No |
| `layoutConfig`     | `String`         | `String`     | Configuration for responsive layout, determining how many columns to display based on screen size. Accepts values like `"max"` or a hyphen-separated list of integers (e.g., `"1-2-3"`). | None | Yes | No |

**Note:**
- **Responsive Layout:** The `MiColumn` component utilizes the `ResponsiveBuilder` to adapt its layout based on screen size. The `layoutConfig` parameter allows for dynamic adjustment of the number of columns displayed, enhancing the component's usability across different devices. **Refer to `ResponsiveBuilder.dart` for details on responsive layout handling within the mEye Framework.**
- **Child Widget Management:** The `children` parameter is essential for defining the content of the `MiColumn`. It accepts a list of widgets, which can include other mEye components, allowing for complex UI compositions. The `resolveChildren` method ensures that only valid widgets are processed, filtering out any null or invalid entries.
- **Spacing and Alignment:** The `spacing`, `mainAxisAlignment`, and `crossAxisAlignment` parameters provide fine control over the layout of child widgets, enabling developers to create visually appealing and well-structured UIs. The spacing is applied using the `applyPadding` method, which wraps each child in a `Padding` widget.
- **Helper Classes:** The component makes use of helper classes such as `DoubleHelper`, `MainAxisAlignmentHelper`, and `CrossAxisAlignmentHelper` for converting JSON values to the appropriate Flutter types. **Refer to their respective files for implementation details and conversion logic within the mEye Framework.**

## Example JSON Configurations

**Example 1: Basic Column with Spacing**
```json
{
    "component": "column",
    "children": [
        {
            "component": "text",
            "text": "First Item"
        },
        {
            "component": "text",
            "text": "Second Item"
        },
        {
            "component": "text",
            "text": "Third Item"
        }
    ],
    "spacing": 10,
    "mainAxisAlignment": "center",
    "crossAxisAlignment": "start"
}
```

**Explanation of Example 1:**
- `component: "column"` - Identifies this configuration as being for a `MiColumn` component.
- `children` - Specifies a list of child components, in this case, three `MiText` components displaying "First Item", "Second Item", and "Third Item". This showcases the ability to nest components within `MiColumn`.
- `spacing: 10` - Sets the vertical spacing between each child widget to `10.0`. This value is processed by `DoubleHelper.get` to ensure it is a valid `double` in Flutter.
- `mainAxisAlignment: "center"` - Aligns the children vertically in the center of the column. This string value is converted to `MainAxisAlignment` using `MainAxisAlignmentHelper.get`.
- `crossAxisAlignment: "start"` - Aligns the children horizontally at the start of the column. This string value is converted to `CrossAxisAlignment` using `CrossAxisAlignmentHelper.get`.

**Example 2: Responsive Column with Dynamic Layout**
```json
{
    "component": "column",
    "children": [
        {
            "component": "text",
            "text": "Item 1"
        },
        {
            "component": "text",
            "text": "Item 2"
        },
        {
            "component": "text",
            "text": "Item 3"
        },
        {
            "component": "text",
            "text": "Item 4"
        }
    ],
    "spacing": 15,
    "layoutConfig": "2-3-4"
}
```

**Explanation of Example 2:**
- `component: "column"` - Identifies this configuration as being for a `MiColumn` component.
- `children` - Specifies a list of four `MiText` components, demonstrating the ability to stack multiple items vertically.
- `spacing: 15` - Sets the vertical spacing between each child widget to `15.0`, processed by `DoubleHelper.get`.
- `layoutConfig: "2-3-4"` - Configures the responsive layout to display 2 columns on extra-large screens, 3 columns on large screens, and 4 columns on medium and smaller screens. This allows for a flexible UI that adapts to different screen sizes.

These examples illustrate the versatility of the `MiColumn` component, showcasing its ability to manage child widgets, apply spacing, and adapt to responsive layouts, all through JSON configuration. For complete customization and features, refer to documentation for `MiStatelessWidget`, `MiText`, and the helper classes used in the mEye Framework.
