import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/Repository/FavoriteRepository.dart';
import 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  final FavoriteRepository _repo;
  final SharedPreferences _prefs;
  List<dynamic> favoritesList = [];

  FavoriteCubit(this._repo, this._prefs) : super(FavoriteInitial());

  void addToFavorite(String apartmentName) async {
    emit(FavoriteLoading());
    try {
      String? token = _prefs.getString('access_token');

      final message = await _repo.toggleFavorite(apartmentName: apartmentName, token: token!);

      final updatedFavorites = await _repo.fetchFavorites(token);
      favoritesList = updatedFavorites;

      emit(FavoriteSuccess(message));

    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }
  void getFavorites() async {
    emit(FavoriteLoading());
    try {
      String? token = _prefs.getString('access_token');
      if (token != null) {
        final favorites = await _repo.fetchFavorites(token);
        favoritesList = favorites;
        emit(FavoriteFetchedSuccess(favoritesList));
      } else {
        emit(FavoriteError("يجب تسجيل الدخول"));
      }
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }

  void removeFromFavorite(String apartmentName) async {
    emit(FavoriteLoading());
    try {
      String? token = _prefs.getString('access_token');
      if (token == null) {
        emit(FavoriteError("يجب تسجيل الدخول"));
        return;
      }

      await _repo.deleteFavorite(apartmentName: apartmentName, token: token);

      final updatedFavorites = await _repo.fetchFavorites(token);
      favoritesList = updatedFavorites;

      emit(FavoriteFetchedSuccess(favoritesList));

    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }
}