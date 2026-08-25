part of 'profile_cubit.dart';

sealed class ProfileState  {}

final class ProfileInitial extends ProfileState {}
final class ProfileUpdateLoading extends ProfileState {}
final class ProfileUpdateError extends ProfileState {
  final String message;

  ProfileUpdateError({required this.message});
}
final class ProfileUpdateSuccess extends ProfileState {}
final class ProfileImagePicked extends ProfileState {
  final File image;

  ProfileImagePicked({required this.image});
}
