class ApartmentModel {
  final int id;
  final String name;
  final String price;
  final int rooms;
  final int city_id;
  final int governorate_id;
  final List<String> pictures;
  final String description;
  final String location;

  ApartmentModel({
    required this.id,
    required this.name,
    required this.price,
    required this.rooms,
    required this.city_id,
    required this.governorate_id,
    required this.pictures,
    required this.description,
    required this.location,

  });

  factory ApartmentModel.fromJson(Map<String, dynamic> json) {
    return ApartmentModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
      name: json['name']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      rooms: json['rooms'] is int ? json['rooms'] : (int.tryParse(json['rooms'].toString()) ?? 0),

      city_id: json['city_id'] is int ? json['city_id'] : (int.tryParse(json['city_id'].toString()) ?? 0),
      governorate_id: json['governorate_id'] is int ? json['governorate_id'] : (int.tryParse(json['governorate_id'].toString()) ?? 0),

      pictures: _parsePictures(json['pictures']),

      description: json['description']?.toString() ?? '',
      location: json['location']?.toString() ?? 'عنوان غير محدد',
    );
  }

  static List<String> _parsePictures(dynamic picturesJson) {
    if (picturesJson == null) return [];
    if (picturesJson is List) {
      return picturesJson.map((e) => e.toString()).toList();
    }
    return [picturesJson.toString()];
  }
}
class ApartmentFilterResponse {
  final String message;
  final List<ApartmentModel> data;

  ApartmentFilterResponse({required this.message, required this.data});

  factory ApartmentFilterResponse.fromJson(Map<String, dynamic> json) {
    return ApartmentFilterResponse(
      message: json['message'] ?? '',
      data: (json['data'] as List?)
          ?.map((e) => ApartmentModel.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}