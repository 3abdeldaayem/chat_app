part of 'presence_cubit.dart';

sealed class PresenceState {}

class PresenceInitial extends PresenceState {}
class PresenceLoaded extends PresenceState {
  final Map<String,dynamic> usersPresence;

  PresenceLoaded({required this.usersPresence});
}
