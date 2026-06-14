import 'package:flutter/material.dart';

@immutable
abstract class FavoriteState {}

class FavoriteInitial extends FavoriteState {}

class FavoriteLoading extends FavoriteState {}

class FavoriteSuccess extends FavoriteState {
  final String message;
  FavoriteSuccess(this.message);
}
class FavoriteFetchedSuccess extends FavoriteState {
  final List<dynamic> favorites;
  FavoriteFetchedSuccess(this.favorites);
}
class FavoriteError extends FavoriteState {
  final String error;
  FavoriteError(this.error);
}