import 'package:dio/dio.dart';
import '../models/ApartmentModel.dart'; // الموديل الموحد
import '../services/FilterService.dart';

class FilterRepository {
  final FilterService _filterService = FilterService();

  Future<List<ApartmentModel>> getFilteredByPrice({
    required String price,
    required String token,
  }) async {
    try {
      final response = await _filterService.filterApartmentsByPrice(price: price, token: token);
      if (response.statusCode == 200) {
        final filterResponse = ApartmentFilterResponse.fromJson(response.data);
        return filterResponse.data;
      }
      throw Exception("Failed to connect to the server");
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<List<ApartmentModel>> getFilteredByGovernorate({
    required String governorateId,
    required String token,
  }) async {
    try {
      final response = await _filterService.filterApartmentsByGovernorate(
        governorateId: governorateId,
        token: token,
      );
      if (response.statusCode == 200) {
        final filterResponse = ApartmentFilterResponse.fromJson(response.data);
        return filterResponse.data;
      }
      throw Exception("Failed to connect to the server");
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<List<ApartmentModel>> getFilteredByRooms({
    required String rooms,
    required String token,
  }) async {
    try {
      final response = await _filterService.filterApartmentsByRooms(
          rooms: rooms,
          token: token
      );
      if (response.statusCode == 200) {
        final filterResponse = ApartmentFilterResponse.fromJson(response.data);
        return filterResponse.data;
      }
      throw Exception("Failed to fetch data");
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<List<ApartmentModel>> getFilteredByCity({
    required String cityId,
    required String token,
  }) async {
    try {
      final response = await _filterService.filterApartmentsByCity(
        cityId: cityId,
        token: token,
      );
      if (response.statusCode == 200) {
        final filterResponse = ApartmentFilterResponse.fromJson(response.data);
        return filterResponse.data;
      }
      throw Exception("Failed to fetch data");
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        return error.response?.data['message'] ?? "Server error";
      }
      return "Make sure you're connected to the network";
    }
    return "An unexpected error occurred";
  }
}