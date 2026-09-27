import 'package:equatable/equatable.dart';

class ProfileState extends Equatable {
  final bool? success;
  final String? msg;
  ProfileState({this.success = false, this.msg});

  ProfileState copyWith({bool? success, String? msg}) {
    return ProfileState(success: success ?? this.success, msg: msg ?? this.msg);
  }

  @override
  List<Object?> get props => [success, msg];
}
