import 'package:equatable/equatable.dart';

class MiNotification extends Equatable {
  final String? messageId;
  final String? title;
  final String? body;
  final Map<String, dynamic>? data;

  const MiNotification({
    this.messageId = '',
    this.title = '',
    this.body = '',
    this.data = const {},
    String? message,
  });

  MiNotification copyWith({
    String? messageId,
    String? title,
    String? body,
    Map<String, dynamic>? payload,
  }) {
    return MiNotification(
      messageId: messageId ?? this.messageId,
      title: title ?? this.title,
      body: body ?? this.body,
      data: payload ?? data,
    );
  }

  @override
  List<Object?> get props => [messageId, title, body, data];
}
