
# MiCheckbox
The `MiCheckbox` component is a Flutter widget for creating interactive checkboxes with optional labels and action capabilities, configurable via JSON.

## Overview
`MiCheckbox` extends `MiStatelessWidget` (defined in `MiStatelessWidget.dart`), serving as a customizable checkbox component within the mEye Framework. It allows users to toggle a boolean state, which can be linked to a key in the application's state management system. The checkbox can also display a label, and it supports action execution upon interaction, making it suitable for various use cases in dynamic user interfaces.

**Component Name:** `checkbox`

In JSON configurations, `MiCheckbox` components are identified using the key `"component": "checkbox"`.

## Parameters
| Parameter Key | JSON Value Type | Flutter Type | Description | Default Value | Nullable | Requires Build |
|---|---|---|---|---|---|---|
| `value` | `String` | `bool` | The key representing the checkbox's state in the application's state management. When the checkbox is toggled, the value associated with this key is updated to reflect the new state (true/false). This key should be formatted as `${key}` (e.g., `${active}`). | None | No | Yes |
| `label` | `String` | `String` | The text label displayed next to the checkbox. If not provided, the checkbox will be rendered without a label. | None | Yes | No |
| `action` | `dynamic` | `dynamic` | A JSON action configuration that is executed when the checkbox is clicked. This allows for additional behaviors or state updates beyond the checkbox's inherent functionality. | None | Yes | No |
| `color` | `String` | `Color` | The color of the checkbox when active. Accepts Flutter color names or hex codes. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Theme default color | Yes | No |
| `width` | `num` (Number) | `double` | The width of the checkbox component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic width) | Yes | No |
| `height` | `num` (Number) | `double` | The height of the checkbox component. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None (Intrinsic height) | Yes | No |
| `padding` | `List<num>` | `EdgeInsets` | Padding to be applied around the checkbox. Expects a list of numbers representing padding values (e.g., `[left, top, right, bottom]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `margin` | `List<num>` | `EdgeInsets` | Margin to be applied around the checkbox. Expects a list of numbers representing margin values (e.g., `[left, top, right, bottom]`). **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | None | Yes | No |
| `alignment` | `String` | `AlignmentGeometry` | How the checkbox should be aligned within its allocated space. Accepts alignment keywords like 'topLeft', 'center', 'bottomRight', etc. Refer to Flutter's `Alignment` documentation. **(Inherited from `MiStatelessWidget` as defined in `MiStatelessWidget.dart` Framework Context File)** | Defaults to `topLeft` | Yes | No |

**Note:**
- **Action-Driven Behavior:** The `MiCheckbox` component is designed to trigger actions when interacted with. The `action` parameter allows for executing additional logic beyond the checkbox's state change. When the checkbox is clicked, it invokes the action defined in the `action` parameter, which can be a JSON object specifying the action type and parameters. This integration with the mEye Framework's action system enables dynamic behavior in response to user interactions.
- **State Management Integration:** The `value` parameter represents a key in the application's state management system. When the checkbox is toggled, the value associated with this key is updated to reflect the new checkbox state (true or false). This allows for seamless integration with the mEye Framework's state management, ensuring that the UI remains in sync with the underlying data model.
- **Inherited Parameters:** The `color`, `alignment`, `width`, `height`, `padding`, and `margin` parameters are inherited from `MiStatelessWidget` (defined in `MiStatelessWidget.dart` Framework Context File). These parameters provide essential styling and layout capabilities for the `MiCheckbox` component within the mEye Framework. **Refer to `MiStatelessWidget.dart` for more details on these inherited parameters.**
- **Styling and Layout Flexibility:** The `MiCheckbox` component allows for customization of its appearance and layout through inherited parameters, enabling developers to create visually appealing and well-structured UIs within the mEye Framework.

## Example JSON Configurations

**Example 1: Basic Checkbox without Label**
```json
{
    "component": "checkbox",
    "value": "${active}",
    "action": {
        "actionType": "updateData",
        "key": "${active}",
        "value": true
    }
}
```

**Explanation of Example 1:**
- `component: "checkbox"` - Identifies this configuration as being for a `MiCheckbox` component.
- `value: "${active}"` - Sets the checkbox's state to be linked with the key `${active}`. When toggled, the state of `${active}` will be updated to reflect the checkbox's new value (true or false).
- `action` - Defines the action to be executed when the checkbox is clicked. In this case, it specifies an action to update the data associated with the key `${active}` to `true`. This demonstrates the action-driven architecture of the mEye Framework, allowing for complex interactions based on user input.

**Example 2: Checkbox with Label**
```json
{
    "component": "checkbox",
    "value": "${notificationsEnabled}",
    "label": "Enable Notifications",
    "action": {
        "actionType": "updateData",
        "key": "${notificationsEnabled}",
        "value": false
    }
}
```

**Explanation of Example 2:**
- `component: "checkbox"` - Identifies this configuration as being for a `MiCheckbox` component.
- `value: "${notificationsEnabled}"` - Links the checkbox's state to the key `${notificationsEnabled}`. The checkbox will reflect the current state of this key, and toggling it will update the key accordingly.
- `label: "Enable Notifications"` - Provides a label for the checkbox, enhancing user understanding of its purpose.
- `action` - Specifies the action to be executed when the checkbox is clicked. In this case, it updates the data associated with the key `${notificationsEnabled}` to `false`. This showcases the flexibility of the `MiCheckbox` component to perform different actions based on user interaction.

These examples illustrate the `MiCheckbox` component's capabilities, demonstrating how it can be configured for various use cases within the mEye Framework. The integration of state management and action-driven behavior allows for dynamic and responsive user interfaces.
