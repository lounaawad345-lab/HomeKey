import 'ApartmentModel.dart';

class BookingModel {
  final int id;
  final int apartmentId;
  final int userId;
  final String status;
  final String startDate;
  final String endDate;
  final String paymentMethod;
  final String paymentStatus;
  final ApartmentModel? apartment;

  BookingModel({
    required this.id,
    required this.apartmentId,
    required this.userId,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.paymentMethod,
    required this.paymentStatus,
    this.apartment,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
      apartmentId: json['appartment_id'] is int ? json['appartment_id'] : (int.tryParse(json['appartment_id'].toString()) ?? 0),
      userId: json['user_id'] is int ? json['user_id'] : (int.tryParse(json['user_id'].toString()) ?? 0),
      status: json['status']?.toString() ?? 'pending',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? 'cash',
      paymentStatus: json['payment_status']?.toString() ?? 'unpaid',
      apartment: json['appartment'] != null
          ? ApartmentModel.fromJson(json['appartment'] as Map<String, dynamic>)
          : null,
    );
  }
}