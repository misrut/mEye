
# MiSpacing
The `MiSpacing` component is a Flutter widget for creating empty space in layouts, configurable via JSON to control size and positioning within the mEye Framework.

## Overview

`MiSpacing` extends `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File), the base class for mEye Framework components, and renders as a `SizedBox` with no content. It is used to create visual separation between other components in a layout. As part of the mEye Framework, it is designed for declarative UI configuration via JSON and integrates with the framework's theme and parameter resolution systems.

**Component Name:** `spacing`

This component is identified in your JSON configurations using the `component` key set to `spacing`.

## Parameters
| Parameter Key | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|---|---|---|---|---|---|---|
| `color` | `String` | `Color` | The color of the component. Can be a color name or hex code. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Theme default color | Yes | No |
| `width` | `num` (Number) | `double` | The width of the component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** |  None (Intrinsic width) | Yes | No |
| `height` | `num` (Number) | `double` | The height of the component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic height) | Yes | No |
| `padding` | `List<num>` | `EdgeInsets` | Padding to be applied around the spacing. Expects a list of numbers representing padding values (e.g., `[left, top, right, bottom]` or `[horizontal, vertical]` or `[all]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `margin` | `List<num>` | `EdgeInsets` | Margin to be applied around the spacing. Expects a list of numbers representing margin values (e.g., `[left, top, right, bottom]` or `[horizontal, vertical]` or `[all]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `alignment` | `String` | `AlignmentGeometry` | How the spacing should be aligned within its allocated space. Accepts alignment keywords like 'topLeft', 'center', 'bottomRight', etc. Refer to Flutter's `Alignment` documentation. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Defaults to `topLeft` | Yes | No |

**Note:**
- **Inherited Parameters:** `color`, `alignment`, `width`, `height`, `padding`, and `margin` are inherited parameters from `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File) and allow for styling and positioning of the `MiSpacing` component within its parent in the mEye Framework. **Refer to `MiStatelessWidget.dart` for more details on these inherited parameters within the mEye Framework.**
- **Layout Parameters:** `width`, `height`, `padding`, and `margin` control the size and spacing of the `MiSpacing` component within the mEye Framework.
- **Purpose:** The `MiSpacing` component is used to create space within layouts. You can control the size of the space by setting the `width` and `height` properties, as well as add `padding` and `margin`.

## Example JSON Configurations

**Example 1: Horizontal Spacing Between Two Text Components**
```json
{
  "component": "row",
  "children": [
    {
      "component": "text",
      "text": "Left Item"
    },
    {
      "component": "spacing",
      "width": 20
    },
    {
      "component": "text",
      "text": "Right Item"
    }
  ]
}
```

**Explanation of Example 1:**
- `component: "row"` - Defines a row layout to contain the components.
- `children` - A list of components within the row.
    - `component: "text"` - Displays the text "Left Item".
    - `component: "spacing"` - Creates a horizontal space.
        - `width: 20` - Sets the width of the spacing to 20 logical pixels.
    - `component: "text"` - Displays the text "Right Item".

**Example 2: Vertical Spacing Between Two Buttons**
```json
{
  "component": "column",
  "children": [
    {
      "component": "button",
      "label": "Button 1"
    },
    {
      "component": "spacing",
      "height": 10
    },
    {
      "component": "button",
      "label": "Button 2"
    }
  ]
}
```

**Explanation of Example 2:**
- `component: "column"` - Defines a column layout to contain the components.
- `children` - A list of components within the column.
    - `component: "button"` - Renders a button with the label "Button 1".
    - `component: "spacing"` - Creates a vertical space.
        - `height: 10` - Sets the height of the spacing to 10 logical pixels.
    - `component: "button"` - Renders a button with the label "Button 2".
