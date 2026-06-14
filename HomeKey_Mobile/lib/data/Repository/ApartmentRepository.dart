import 'package:dio/dio.dart';
import '../models/ApartmentModel.dart';
import '../services/ApartmentService.dart';

class ApartmentRepository {
  final ApartmentService service;
  ApartmentRepository(this.service);

  Future<dynamic> createApartment(List<String> images, Map<String, dynamic> data, String token) async {
    try {
      final response = await service.addApartment(
        filePaths: images,
        apartmentData: data,
        token: token,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data != null && response.data['data'] != null) {
          return ApartmentModel.fromJson(response.data['data']);
        }
        return response.data['message'] ?? "Success";
      }else {
        throw "The add operation failed";
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<String> editApartment(int id, Map<String, dynamic> body, List<String> imagePaths, String token) async {
    try {
      body['_method'] = 'PUT';

      FormData formData = FormData.fromMap(body);

      if (imagePaths.isNotEmpty) {
        await _appendImages(formData, imagePaths);
      }

      final response = await service.updateApartment(id, formData, token);

      return response.data['message'] ?? "Apartment updated successfully!";
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw "An unexpected error occurred: ${e.toString()}";
    }
  }

  Future<String> deleteApartment(int id, String token) async {
    try {
      final response = await service.deleteApartment(id, token);
      return response.data['message'] ?? "Deleted successfully";
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<ApartmentModel>> fetchAllApartments(String token) async {
    try {
      final response = await service.getMyApartments(token);

      List<dynamic> data = response.data['data'];

      return data.map((item) => ApartmentModel.fromJson(item)).toList();

    } on DioException catch (e) {
      throw e.message ?? "An unexpected error occurred";
    }
  }


  Future<void> _appendImages(FormData formData, List<String> imagePaths) async {
    for (String path in imagePaths) {
      formData.files.add(MapEntry(
        "pictures[]",
        await MultipartFile.fromFile(
          path,
          filename: path.split('/').last,
        ),
      ));
    }
  }

  String _handleDioError(DioException e) {
    if (e.response != null) {
      final serverMessage = e.response?.data['message'];
      final serverErrors = e.response?.data['errors'];

      if (serverErrors != null) {
        return "$serverMessage: ${serverErrors.toString()}";
      }
      return serverMessage ?? "Unexpected server error";
    }
    return "Failed to connect to the server, check your internet connection";
  }
}