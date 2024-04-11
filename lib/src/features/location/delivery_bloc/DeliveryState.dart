// part of 'DeliveryBloc.dart';

// class DeliveryState extends Equatable {
//   final bool sharingLocation;
//   final LocationStatus status;
//   final int orderCount;

//   const DeliveryState({
//     this.sharingLocation = false,
//     this.status = LocationStatus.loading,
//     this.orderCount = 0,
//   });

//   DeliveryState copyWith({
//     bool? sharingLocation,
//     LocationStatus? status,
//     int? orderCount,
//   }) {
//     return DeliveryState(
//       sharingLocation: sharingLocation ?? this.sharingLocation,
//       status: status ?? this.status,
//       orderCount: orderCount ?? this.orderCount,
//     );
//   }

//   @override
//   List<Object?> get props => [sharingLocation, status, orderCount];
// }

// enum LocationStatus {
//   loading,
//   serviceEnabled,
//   serviceDisabled,
//   permissionDenied,
//   permissionDeniedForever,
//   consentNotReceived,
//   error
// }
