@Deprecated("Use the new Param in Param.dart instead. This class will be removed by the end of February 2025")
class ParamDeprecated<T, E> {
  final T? Function(E?)? helper;
  final dynamic value;
  final dynamic defaultValue;

  const ParamDeprecated(
    this.value, [
    this.helper,
    this.defaultValue,
  ]);

  ParamDeprecated<T, E> copyWith({
    T? Function(E?)? helper,
    dynamic value,
    dynamic defaultValue,
  }) {
    return ParamDeprecated<T, E>(
      helper ?? this.helper,
      value ?? this.value,
      defaultValue ?? this.defaultValue,
    );
  }

  static ParamDeprecated<T, E>? nullable<T, E>(
    dynamic value, [
    T? Function(E?)? helper,
    dynamic defaultValue,
  ]) {
    if (value != null || defaultValue != null) {
      return ParamDeprecated<T, E>(value, helper, defaultValue);
    }
    return null;
  }
}
