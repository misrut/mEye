import 'package:equatable/equatable.dart';
import 'package:meye/src/core/config/MiDataKeys.dart';

class User extends Equatable {
  final Map data;
  final MiDataKeys keys;

  const User({
    this.data = const {},
    this.keys = MiDataKeys.defaults,
  });

  const User.fromJson(Map<String, Object?> json)
      : this(
          data: json,
        );

  static const empty = User(data: {});

  bool get isEmpty => data[keys.userId] == null;

  String? get role => data[keys.merchRole] as String?;

  String? get merchId => data[keys.merchId]?.toString();

  String? get userId => data[keys.userId]?.toString();

  String? get userType => data[keys.userType]?.toString();

  String? get merchantType => data[keys.merchantType]?.toString();

  User copyWith(
    Map? data,
  ) {
    return User(
      data: data ?? this.data,
      keys: keys,
    );
  }

  @override
  List<Object?> get props => [data];
}
