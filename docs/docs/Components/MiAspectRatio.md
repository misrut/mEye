
# MiAspectRatio
The `MiAspectRatio` component is a Flutter widget that maintains a specific aspect ratio for its child widget, configurable via JSON.

## Overview

`MiAspectRatio` extends `MiStatelessWidget` (defined in `MiStatelessWidget.dart`), providing a way to enforce a specific width-to-height ratio for its child widget. This is particularly useful for responsive designs where maintaining proportions is essential. The aspect ratio can be dynamically set through JSON configuration, allowing for flexible UI designs within the mEye Framework.

**Component Name:** `aspectRatio`

In JSON configurations, `MiAspectRatio` components are identified using the key `"component": "aspectRatio"`.

## Parameters
| Parameter Key | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|---|---|---|---|---|---|---|
| `child` | `Map` | `Widget` | The child widget to be displayed within the aspect ratio container. This can be any widget, and if not provided, the component will render nothing. | None (renders nothing if missing) | Yes | No |
| `aspectRatio` | `num` | `double` | The aspect ratio of the child widget, defined as width divided by height. Converted from JSON `num` to Flutter `double` using `DoubleHelper.get` (defined in `DoubleHelper.dart`). | None | Yes | No |
| `color` | `String` | `Color` | The background color of the component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Theme default color | Yes | No |
| `width` | `num` (Number) | `double` | The width of the component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic width) | Yes | No |
| `height` | `num` (Number) | `double` | The height of the component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic height) | Yes | No |
| `padding` | `List<num>` | `EdgeInsets` | Padding to be applied around the child widget. Expects a list of numbers representing padding values (e.g., `[left, top, right, bottom]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `margin` | `List<num>` | `EdgeInsets` | Margin to be applied around the component. Expects a list of numbers representing margin values (e.g., `[left, top, right, bottom]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `alignment` | `String` | `AlignmentGeometry` | How the child should be aligned within its allocated space. Accepts alignment keywords like 'topLeft', 'center', 'bottomRight', etc. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Defaults to `topLeft` | Yes | No |

**Note:**
- **Inherited Parameters:** `color`, `alignment`, `width`, `height`, `padding`, and `margin` are inherited parameters from `MiStatelessWidget` (defined in `MiStatelessWidget.dart`), providing essential styling and positioning capabilities within the mEye Framework. **Refer to `MiStatelessWidget.dart` for more details on these inherited parameters.**
- **Conditional Rendering:** If the `aspectRatio` parameter is not provided or resolves to null, the `MiAspectRatio` component will render the child widget directly without enforcing any aspect ratio.
- **Helper Classes:** The `aspectRatio` parameter is processed using `DoubleHelper.get` to ensure correct type conversion from JSON to Flutter's `double`. **Refer to `DoubleHelper.dart` for details on the conversion logic.**
- **Framework Context Summary:** The `MiAspectRatio` component is designed to be used within the larger mEye Framework, which emphasizes declarative UI configuration via JSON and component reusability. Understanding the mEye Framework's architecture (as detailed in `MiCubit.dart`, `ComponentConfig.dart`, and other relevant files) will provide a deeper understanding of how `MiAspectRatio` and other components are intended to be used within an mEye application.

## Example JSON Configurations

**Example 1: Basic Aspect Ratio Container**
```json
{
    "component": "aspectRatio",
    "aspectRatio": 16/9,
    "child": {
        "component": "text",
        "text": "This is a 16:9 aspect ratio container.",
        "color": "white"
    },
    "color": "blue",
    "padding": [10, 10, 10, 10]
}
```

**Explanation of Example 1:**
- `component: "aspectRatio"` - Identifies this configuration as being for a `MiAspectRatio` component.
- `aspectRatio: 16/9` - Sets the aspect ratio of the container to 16:9, ensuring that the width is 16 units for every 9 units of height. This value is processed by `DoubleHelper.get` to convert from JSON `num` to Flutter `double`.
- `child` - Specifies the child widget to be displayed within the aspect ratio container. In this case, it is a `MiText` component.
    - `component: "text"` - Indicates that the child is a text component.
    - `text: "This is a 16:9 aspect ratio container."` - Sets the text content to be displayed.
    - `color: "white"` - Sets the text color to white.
- `color: "blue"` - Sets the background color of the `MiAspectRatio` component to blue.
- `padding: [10, 10, 10, 10]` - Applies uniform padding of 10 units around the child widget.

**Example 2: Aspect Ratio with Custom Child Widget**
```json
{
    "component": "aspectRatio",
    "aspectRatio": 1,
    "child": {
        "component": "image",
        "src": "https://example.com/image.png"
    },
    "color": "grey",
    "width": 200,
    "height": 200
}
```

**Explanation of Example 2:**
- `component: "aspectRatio"` - Identifies this configuration as being for a `MiAspectRatio` component.
- `aspectRatio: 1` - Sets the aspect ratio to 1:1, making the container a square.
- `child` - Specifies the child widget to be displayed within the aspect ratio container. In this case, it is an image component.
    - `component: "image"` - Indicates that the child is an image component.
    - `src: "https://example.com/image.png"` - Specifies the source URL for the image to be displayed.
- `color: "grey"` - Sets the background color of the `MiAspectRatio` component to grey.
- `width: 200` - Sets a fixed width of 200 units for the aspect ratio container.
- `height: 200` - Sets a fixed height of 200 units for the aspect ratio container.

These examples demonstrate how to use the `MiAspectRatio` component to enforce specific aspect ratios for various child widgets, showcasing the flexibility and configurability of the mEye Framework.
