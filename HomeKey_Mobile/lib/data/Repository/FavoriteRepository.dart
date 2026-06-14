import 'package:dio/dio.dart';
import '../services/FavoriteService.dart';

class FavoriteRepository {
  final FavoriteService _service;
  FavoriteRepository(this._service);

  Future<String> toggleFavorite({required String apartmentName, required String token}) async {
    try {
      await _service.addToFavorites(apartmentName: apartmentName, token: token);
      return "Added to favorites successfully";
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Appartment already in favorites";
    } catch (e) {
      throw "An unexpected error occurredع";
    }
  }
  Future<List<dynamic>> fetchFavorites(String token) async {
    try {
      return await _service.getFavorites(token);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Failed to load favorites";
    }
  }
  Future<String> deleteFavorite({required String apartmentName, required String token}) async {
    try {
      await _service.removeFromFavorites(apartmentName: apartmentName, token: token);
      return "Removed from favorites successfully";
    } catch (e) {
      throw "Delete failed";
    }
  }

}