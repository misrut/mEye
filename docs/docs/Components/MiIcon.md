# MiIcon

The `MiIcon` component is a Flutter widget that displays an icon, either as an `IconData` or an SVG string. It allows customization of the icon size and color, making it versatile for various UI designs.

---

## Component Overview

- **Component Name**: `icon`
- **Class**: `MiIcon`
- **Type**: Stateless Icon Widget
- **Description**: Renders an icon based on the provided configuration, supporting both standard icons and SVG icons with customizable size and color.

---

## Parameters

| Parameter | Type                | JSON Type | Default Value | Nullable | Requires Build | Description                                                            |
|-----------|---------------------|-----------|---------------|----------|----------------|------------------------------------------------------------------------|
| `icon`    | `dynamic`           | `String`  | `null`        | No       | Yes            | The identifier for the icon to display, can be an IconData or SVG string. |
| `size`    | `double`            | `num`     | `null`        | Yes      | No             | The size of the icon in logical pixels.                                |
| `color`   | `Color`             | `String`  | `null`        | Yes      | No             | The color of the icon, specified as a hex string (e.g., "#FF0000").   |

---

## Example JSON Configuration

```json
{
    "component": "icon",
    "icon": "home",
    "size": 24,
    "color": "#FF0000",
    "width": 50,
    "height": 50,
    "alignment": "center"
}
```

---

## Usage Notes

### 1. Required Parameters  
- `icon` must be provided in the JSON configuration.  

### 2. Defaults  
- If `size` is not specified, it defaults to `24`.  
- The icon color defaults to `resolveColor('t1')` if not provided.  

### 3. Behavior of Properties  
- The `size` parameter determines the dimensions of the icon.  
- If the `icon` is an SVG string, it will be rendered using `SvgPicture.string`.  
- If the `icon` is an `IconData`, it will be rendered using the `Icon` widget.  

### 4. Special Handling  
- The `color` parameter can accept hex color strings.  
- Ensure that the `icon` string is valid; otherwise, the widget will return `null`.  
