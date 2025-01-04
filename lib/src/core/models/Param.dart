class Param<T, E> {
  final String key;
  final E? defaultValue;
  final T? Function(E?)? helper;
  final bool nullable;
  final bool requiresBuild;

  const Param(
    this.key, {
    this.defaultValue,
    this.helper,
    this.nullable = true,
    this.requiresBuild = false,
  });

  Param<T, E> copyWith({
    String? value,
    E? defaultValue,
    T? Function(E?)? helper,
    bool? nullable,
    bool? requiresBuild,
  }) {
    return Param<T, E>(
      value ?? this.key,
      helper: helper ?? this.helper,
      defaultValue: defaultValue ?? this.defaultValue,
      nullable: nullable ?? this.nullable,
      requiresBuild: requiresBuild ?? this.requiresBuild,
    );
  }
}
