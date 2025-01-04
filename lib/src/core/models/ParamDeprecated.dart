@Deprecated("Use the new Param in Param.dart instead. This class will be removed by the end of February 2025")
class Param<T, E> {
  final T? Function(E?)? helper;
  final dynamic value;
  final dynamic defaultValue;

  const Param(
    this.value, [
    this.helper,
    this.defaultValue,
  ]);

  Param<T, E> copyWith({
    T? Function(E?)? helper,
    dynamic value,
    dynamic defaultValue,
  }) {
    return Param<T, E>(
      helper ?? this.helper,
      value ?? this.value,
      defaultValue ?? this.defaultValue,
    );
  }

  static Param<T, E>? nullable<T, E>(
    dynamic value, [
    T? Function(E?)? helper,
    dynamic defaultValue,
  ]) {
    if (value != null || defaultValue != null) {
      return Param<T, E>(value, helper, defaultValue);
    }
    return null;
  }
}
