import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import '../Basic/dio_factory.dart';
import '../bloc/booking_cubit.dart';
import '../bloc/booking_state.dart';
import '../bloc/favorite_cubit.dart';
import '../bloc/favorite_state.dart';
import '../bloc/review_cubit.dart';
import '../bloc/review_state.dart';
import '../bloc/theme_cubit.dart';
import '../data/models/ApartmentModel.dart';

class ApartmentDetailsScreen extends StatefulWidget {
  final ApartmentModel apartment;

  const ApartmentDetailsScreen({super.key, required this.apartment});

  @override
  State<ApartmentDetailsScreen> createState() => _ApartmentDetailsScreenState();
}

class _ApartmentDetailsScreenState extends State<ApartmentDetailsScreen> {
  double userRating = 4.5;
  bool isFavorite = false;
  final Dio _dio = DioFactory.getDio();


  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color myPink = Color(0xFFF8BBD0);
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return MultiBlocListener(
      listeners: [
        BlocListener<BookingCubit, BookingState>(
          listener: (context, state) {
            if (state is BookingLoading) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator(color: myPink)),
              );
            } else if (state is BookingSuccess) {
              if (Navigator.canPop(context)) Navigator.pop(context);
              _showSnackBar(state.message, Colors.green);
            } else if (state is BookingError) {
              if (Navigator.canPop(context)) Navigator.pop(context);
              _showSnackBar(state.errorMessage, Colors.red);
            }
          },
        ),
        BlocListener<ReviewCubit, ReviewState>(
          listener: (context, state) {
            if (state is ReviewLoading) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator(color: myPink)),
              );
            } else if (state is ReviewSuccess) {
              if (Navigator.canPop(context)) Navigator.pop(context);
              _showSnackBar(state.message, Colors.green);
            } else if (state is ReviewError) {
              if (Navigator.canPop(context)) Navigator.pop(context);
              _showSnackBar(state.error, Colors.red);
            }
          },
        ),
        BlocListener<FavoriteCubit, FavoriteState>(
          listener: (context, state) {
            if (state is FavoriteLoading) {
            }
            if (state is FavoriteSuccess) {
              setState(() => isFavorite = true);
              _showSnackBar(state.message, Colors.green);
            } else if (state is FavoriteError) {
              _showSnackBar(state.error, Colors.red);
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.pink.shade50,
          elevation: 0,
          leading: IconButton(
            icon: Icon(isArabic ? Icons.arrow_back_ios_new : Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.black),
              onPressed: (){
                if(!isFavorite) {
                  context.read<FavoriteCubit>().addToFavorite(widget.apartment.name);
                }
              },
            ),
          ],
          title: Text(
            isArabic ? "تفاصيل الشقة" : "Apartment details",
            style: const TextStyle(color: Color(0xFFF48FB1), fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageGallery(),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.apartment.name,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        children: [
                          Text(
                            isArabic ? "قيم هذه الشقة" : "Rate this apartment",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          RatingBar.builder(
                            initialRating: userRating,
                            minRating: 1,
                            allowHalfRating: true,
                            itemCount: 5,
                            itemSize: 35,
                            itemBuilder: (context, _) => const Icon(Icons.star_rounded, color: Colors.amber),
                            onRatingUpdate: (rating) => setState(() => userRating = rating),
                          ),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            height: 45,
                            child: ElevatedButton(
                              onPressed: () => context.read<ReviewCubit>().submitReview(widget.apartment.name, userRating),
                              style: ElevatedButton.styleFrom(backgroundColor: myPink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                              child: Text(
                                isArabic ? "إرسال التقييم" : "Submit Review",
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildInfoChip(Icons.king_bed_outlined, isArabic ? "${widget.apartment.rooms} غرف" : "${widget.apartment.rooms} Rooms"),
                        _buildPriceTag(widget.apartment.price, myPink, isArabic),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Text(
                      isArabic ? "الوصف" : "Description",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildExpandableContainer(widget.apartment.description),
                    const SizedBox(height: 30),
                    Text(
                      isArabic ? "تفاصيل الموقع" : "Location Details",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildLocationContainer(),
                    const SizedBox(height: 40),
                    _buildActionButtons(myPink, isArabic),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGallery() {
    return SizedBox(
      height: 300,
      child: PageView.builder(
        itemCount: widget.apartment.pictures.length,
        controller: PageController(viewportFraction: 0.9),
        itemBuilder: (context, index) {
          String baseUrl = _dio.options.baseUrl;
          String domainUrl = baseUrl.replaceAll('/api/', '');
          final String fullImageUrl = "$domainUrl/storage/${widget.apartment.pictures[index]}";
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(fullImageUrl, fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpandableContainer(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(15)),
      child: Text(text, style: const TextStyle(color: Colors.black54, height: 1.5)),
    );
  }

  Widget _buildLocationContainer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.blueGrey.shade50, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          const Icon(Icons.pin_drop, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(child: Text(widget.apartment.location, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Color myPink, bool isArabic) {
    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: () async {
              DateTimeRange? pickedRange = await showDateRangePicker(
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime(2035),
                builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: myPink)),
                    child: child!),
              );

              if (pickedRange != null) {
                String sDate = DateFormat('yyyy-MM-dd').format(pickedRange.start);
                String eDate = DateFormat('yyyy-MM-dd').format(pickedRange.end);
                context.read<BookingCubit>().submitBooking(
                    apartmentName: widget.apartment.name, startDate: sDate, endDate: eDate);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: myPink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            child: Text(
              isArabic ? "احجز الآن" : "Book Now",
              style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceTag(String price, Color color, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          isArabic ? "السعر الإجمالي" : "Total Price",
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          isArabic ? "$price ل.س" : "$price S.Y",
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(color: Colors.pink.shade50, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.pink),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}