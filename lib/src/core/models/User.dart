import 'package:equatable/equatable.dart';

class User extends Equatable {
  final Map<String, dynamic> data;

  const User({
    this.data = const {},
  });

  const User.fromJson(Map<String, Object?> json)
      : this(
          data: json,
        );

  static const empty = User(data: {});

  bool get isEmpty => data['USER_ID'] == null;

  String? get role => data['MERCH_ROLE'] as String?;

  String? get merchId => data['MERCH_ID']?.toString();

  String? get userId => data['USER_ID']?.toString();

  String? get userType => data['USER_TYPE']?.toString();

  User copyWith(
    Map<String, dynamic>? data,
  ) {
    return User(
      data: data ?? this.data,
    );
  }

  @override
  List<Object?> get props => [data];
}
