class StateVariable<T> {
  final String name;
  final T value;

  const StateVariable(String variableName, T initialValue)
      : name = variableName,
        value = initialValue;

  StateVariable<T> copyWith({
    String? name,
    T? value,
  }) {
    return StateVariable<T>(
      name ?? this.name,
      value ?? this.value,
    );
  }
}
