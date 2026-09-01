import 'package:equatable/equatable.dart';
import 'package:tempogo/core/utils/status_util.dart';

class HomeState extends Equatable {
  final StatusUtil? status;
  final String? message;

  const HomeState({this.status, this.message});
  HomeState copyWith({StatusUtil? status, String? message}) {
    return HomeState(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, message];
}
