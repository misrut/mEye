import 'package:equatable/equatable.dart';

class LatLong extends Equatable {
  final double? lat;
  final double? long;

  const LatLong({
    required this.lat,
    required this.long,
  });

  factory LatLong.empty() {
    return const LatLong(
      lat: null,
      long: null,
    );
  }

  LatLong copyWith({
    double? lat,
    double? long,
  }) {
    return LatLong(
      lat: lat ?? this.lat,
      long: long ?? this.long,
    );
  }

  Map toMap() {
    return {
      "lat": lat,
      "long": long,
    };
  }

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => [lat, long];
}
