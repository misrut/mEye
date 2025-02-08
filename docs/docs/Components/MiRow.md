
# MiRow
The `MiRow` component is a Flutter widget for arranging child widgets in a horizontal layout, configurable via JSON.

## Overview
`MiRow` extends `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File) and is designed to facilitate the creation of flexible and responsive row layouts within the mEye Framework. It supports various alignment options, spacing configurations, and the ability to wrap children into multiple lines if necessary. This component leverages the framework's declarative JSON configuration to allow for dynamic UI generation and management.

**Component Name:** `row`

In JSON configurations, `MiRow` components are identified using the key `"component": "row"`.

## Parameters
| Parameter Key         | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|-----------------------|------------------|--------------|-------------|---------------|----------|----------------|
| `children`            | `List`           | `List<Widget>` | A list of child widgets to be arranged in the row. Each child should be a valid widget. | None | No | No |
| `mainAxisAlignment`   | `String`         | `MainAxisAlignment` | Defines how the children are aligned along the main axis (horizontal). Accepts values like `"start"`, `"end"`, `"center"`, `"spaceBetween"`, etc. | `"start"` | Yes | No |
| `crossAxisAlignment`   | `String`         | `CrossAxisAlignment` | Defines how the children are aligned along the cross axis (vertical). Accepts values like `"start"`, `"end"`, `"center"`, etc. | `"center"` | Yes | No |
| `runAxisAlignment`    | `String`         | `WrapAlignment` | Defines how the wrapped rows are aligned. Accepts values like `"start"`, `"end"`, `"center"`, etc. | `"start"` | Yes | No |
| `spacing`             | `num`            | `double`     | The space between the children in the row. | `16.0` | Yes | No |
| `runSpacing`          | `num`            | `double`     | The space between the rows when wrapping occurs. | `0.0` | Yes | No |
| `wrap`                | `bool`           | `bool`       | Determines whether the row should wrap its children into multiple lines if they exceed the available width. | `false` | Yes | No |
| `flexibleChildren`     | `bool`           | `bool`       | If `true`, allows children to be wrapped in a `Flexible` widget, enabling them to expand and fill available space. | `false` | Yes | No |
| `color`               | `String`         | `Color`      | The background color of the row. Can be a color name or hex code. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Theme default color | Yes | No |
| `padding`             | `List<num>`      | `EdgeInsets` | Padding to be applied around the row. Expects a list of numbers representing padding values (e.g., `[left, top, right, bottom]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `margin`              | `List<num>`      | `EdgeInsets` | Margin to be applied around the row. Expects a list of numbers representing margin values (e.g., `[left, top, right, bottom]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `alignment`           | `String`         | `AlignmentGeometry` | How the row should be aligned within its allocated space. Accepts alignment keywords like 'topLeft', 'center', 'bottomRight', etc. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Defaults to `topLeft` | Yes | No |
| `width`               | `num`            | `double`     | The width of the row. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic width) | Yes | No |
| `height`              | `num`            | `double`     | The height of the row. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic height) | Yes | No |

**Note:**
- **Inherited Parameters:** `color`, `alignment`, `width`, `height`, `padding`, and `margin` are inherited parameters from `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File) and allow for styling and positioning of the `MiRow` component within its parent in the mEye Framework. **Refer to `MiStatelessWidget.dart` for more details on these inherited parameters within the mEye Framework.**
- **Flexible Children:** The `flexibleChildren` parameter allows for dynamic resizing of child widgets, enhancing the layout's responsiveness. If set to `true`, each child will be wrapped in a `Flexible` widget, allowing them to expand and fill the available space.
- **Conditional Rendering:** The `wrap` parameter determines whether the children should wrap into multiple lines when they exceed the available width. If `wrap` is `false`, a standard `Row` is used; if `true`, a `Wrap` widget is employed.
- **Helper Classes:** The component utilizes helper classes like `MainAxisAlignmentHelper`, `CrossAxisAlignmentHelper`, `WrapAlignmentHelper`, and `WrapCrossAlignmentHelper` for resolving alignment parameters from JSON to Flutter types. **Refer to these helper classes for details on their implementation and usage within the mEye Framework.**
- **Framework Context Summary:** The `MiRow` component is designed to be used within the larger "mEye Framework," which emphasizes declarative UI configuration via JSON and component reusability. Understanding the mEye Framework's architecture (as detailed in `MiCubit.dart`, `ComponentConfig.dart`, `IMiWidgetBuilder.dart`, `MiFactory.dart` Framework Context Files) will provide a deeper understanding of how `MiRow` and other components are intended to be used within an mEye application.

## Example JSON Configurations

**Example 1: Basic Row with Children**
```json
{
    "component": "row",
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
        }
    ],
    "mainAxisAlignment": "center",
    "crossAxisAlignment": "start",
    "spacing": 10,
    "wrap": false
}
```

**Explanation of Example 1:**
- `component: "row"` - Identifies this configuration as being for a `MiRow` component.
- `children` - Specifies a list of child components, each defined as a `MiText` component with text content. This demonstrates the ability to nest components within the `MiRow`.
- `mainAxisAlignment: "center"` - Aligns the children in the center along the main axis (horizontal). This value is resolved using `MainAxisAlignmentHelper`.
- `crossAxisAlignment: "start"` - Aligns the children at the start along the cross axis (vertical). This value is resolved using `CrossAxisAlignmentHelper`.
- `spacing: 10` - Sets the space between the children to `10.0`. This value will be applied as padding between each child widget.
- `wrap: false` - Indicates that the row should not wrap its children into multiple lines, using a standard `Row` widget.

**Example 2: Wrapped Row with Flexible Children**
```json
{
    "component": "row",
    "children": [
        {
            "component": "text",
            "text": "Item A"
        },
        {
            "component": "text",
            "text": "Item B"
        },
        {
            "component": "text",
            "text": "Item C"
        },
        {
            "component": "text",
            "text": "Item D"
        },
        {
            "component": "text",
            "text": "Item E"
        }
    ],
    "mainAxisAlignment": "spaceBetween",
    "crossAxisAlignment": "center",
    "spacing": 8,
    "wrap": true,
    "flexibleChildren": true
}
```

**Explanation of Example 2:**
- `component: "row"` - Identifies this configuration as being for a `MiRow` component.
- `children` - Specifies a list of child components, each defined as a `MiText` component with text content. This showcases the ability to nest multiple components within the `MiRow`.
- `mainAxisAlignment: "spaceBetween"` - Distributes the children evenly along the main axis, with space between them. This value is resolved using `MainAxisAlignmentHelper`.
- `crossAxisAlignment: "center"` - Aligns the children in the center along the cross axis. This value is resolved using `CrossAxisAlignmentHelper`.
- `spacing: 8` - Sets the space between the children to `8.0`. This value will be applied as padding between each child widget.
- `wrap: true` - Indicates that the row should wrap its children into multiple lines if they exceed the available width, using a `Wrap` widget.
- `flexibleChildren: true` - Allows each child to be wrapped in a `Flexible` widget, enabling them to expand and fill available space, enhancing the layout's responsiveness.

These examples illustrate the versatility of the `MiRow` component, demonstrating both basic and advanced configurations for child arrangement, alignment, spacing, and wrapping behavior, emphasizing the role of JSON configuration and the mEye Framework's architecture.
