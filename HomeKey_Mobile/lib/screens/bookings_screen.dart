import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../Basic/dio_factory.dart';
import '../bloc/fetch_bookings_cubit.dart';
import '../bloc/fetch_bookings_state.dart';
import '../bloc/edit_booking_cubit.dart';
import '../bloc/edit_booking_state.dart';
import '../bloc/cancel_booking_cubit.dart';
import '../bloc/cancel_booking_state.dart';
import '../bloc/current_booking_cubit.dart';
import '../bloc/current_booking_state.dart';
import '../bloc/past_booking_cubit.dart';
import '../bloc/past_booking_state.dart';
import '../bloc/canceled_booking_cubit.dart';
import '../bloc/canceled_booking_state.dart';
import '../bloc/theme_cubit.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

    const Color myPink = Color(0xFFF8BBD0);
    const Color darkPink = Color(0xFFF06292);

    return MultiBlocListener(
      listeners: [
        BlocListener<EditBookingCubit, EditBookingState>(
          listener: (context, state) {
            if (state is EditBookingError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.redAccent));
            }
            if (state is EditBookingSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.green));
              _refreshAllBlocs(context);
            }
          },
        ),
        BlocListener<CancelBookingCubit, CancelBookingState>(
          listener: (context, state) {
            if (state is CancelBookingError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.redAccent));
            }
            if (state is CancelBookingSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.orange));
              _refreshAllBlocs(context);
            }
          },
        ),
      ],
      child: DefaultTabController(
        length: 5,
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.pink.shade50,
            elevation: 0,
            centerTitle: true,
            title: Text(
              isArabic ? "الحجوزات" : "Bookings",
              style: const TextStyle(color: darkPink, fontWeight: FontWeight.bold),
            ),
            bottom: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: darkPink,
              labelColor: darkPink,
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: [
                Tab(text: isArabic ? "الكل" : "All"),
                Tab(text: isArabic ? "الحالية" : "Current"),
                Tab(text: isArabic ? "القادمة" : "Upcoming"),
                Tab(text: isArabic ? "السابقة" : "Past"),
                Tab(text: isArabic ? "الملغاة" : "Canceled"),
              ],
            ),
          ),
          body: RefreshIndicator(
            color: myPink,
            onRefresh: () async => _refreshAllBlocs(context),
            child: BlocBuilder<FetchBookingsCubit, FetchBookingsState>(
              builder: (context, state) {
                if (state is FetchBookingsLoading) return const Center(child: CircularProgressIndicator(color: myPink));
                if (state is FetchBookingsError) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.7,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                          const SizedBox(height: 10),
                          Text(state.message, style: const TextStyle(color: Colors.grey)),
                          TextButton(
                            onPressed: () => _refreshAllBlocs(context),
                            child: Text(
                              isArabic ? "إعادة المحاولة" : "Retry",
                              style: const TextStyle(color: myPink, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state is FetchBookingsSuccess) {
                  final allBookings = state.bookings;
                  final now = DateTime.now();
                  final upcomingBookings = allBookings.where((b) {
                    final start = DateTime.tryParse(b.startDate) ?? now;
                    return b.status != 'canceled' && b.status != 'cancelled' && start.isAfter(now);
                  }).toList();

                  return TabBarView(
                    children: [
                      _buildBookingList(context, allBookings, isArabic),
                      BlocBuilder<CurrentBookingCubit, CurrentBookingState>(
                        builder: (context, s) {
                          if (s is CurrentBookingLoading) return const Center(child: CircularProgressIndicator(color: myPink));
                          if (s is CurrentBookingSuccess) return _buildBookingList(context, s.currentBookings, isArabic);
                          return Center(child: Text(isArabic ? "لا توجد حجوزات حالية نشطة." : "No current bookings active."));
                        },
                      ),
                      _buildBookingList(context, upcomingBookings, isArabic),
                      BlocBuilder<PastBookingCubit, PastBookingState>(
                        builder: (context, s) {
                          if (s is PastBookingLoading) return const Center(child: CircularProgressIndicator(color: myPink));
                          if (s is PastBookingSuccess) return _buildBookingList(context, s.pastBookings, isArabic);
                          return Center(child: Text(isArabic ? "لا توجد حجوزات سابقة." : "No past bookings found."));
                        },
                      ),
                      BlocBuilder<CanceledBookingCubit, CanceledBookingState>(
                        builder: (context, s) {
                          if (s is CanceledBookingLoading) return const Center(child: CircularProgressIndicator(color: myPink));
                          if (s is CanceledBookingSuccess) return _buildBookingList(context, s.canceledBookings, isArabic);
                          return Center(child: Text(isArabic ? "لا توجد حجوزات ملغاة." : "No canceled bookings found."));
                        },
                      ),
                    ],
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
  }

  void _refreshAllBlocs(BuildContext context) {
    context.read<FetchBookingsCubit>().getMyBookings();
    context.read<CurrentBookingCubit>().getCurrentBookings();
    context.read<PastBookingCubit>().getPastBookings();
    context.read<CanceledBookingCubit>().getCanceledBookings();
  }

  Widget _buildBookingList(BuildContext context, List<dynamic> bookings, bool isArabic) {
    if (bookings.isEmpty) {
      return Center(
        child: Text(
          isArabic ? "لا توجد حجوزات في هذا القسم." : "No bookings in this section.",
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      );
    }

    final Dio dio = DioFactory.getDio();
    final String baseUrl = dio.options.baseUrl;
    final String domainUrl = baseUrl.replaceAll('/api/', '');

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final bool isMap = booking is Map;

        final String startDate = isMap ? (booking['start_date'] ?? '') : booking.startDate;
        final String endDate = isMap ? (booking['end_date'] ?? '') : booking.endDate;
        final String status = isMap ? (booking['status'] ?? '') : booking.status;

        final dynamic apartment = isMap
            ? (booking['appartment'] ?? booking['apartment'] ?? booking['appartments'])
            : (booking.apartment);

        String aptName = isArabic ? "اسم العقار" : "Apartment Name";
        String aptPrice = "0";
        String firstImage = "";

        if (apartment != null) {
          if (apartment is Map) {
            aptName = apartment['name'] ?? apartment['title'] ?? (isArabic ? "اسم العقار" : "Apartment Name");
            aptPrice = (apartment['price'] ?? "0").toString();
            final pictures = apartment['pictures'];
            if (pictures != null && pictures is List && pictures.isNotEmpty) {
              firstImage = pictures.first.toString();
            }
          } else {
            aptName = apartment.name ?? (isArabic ? "اسم العقار" : "Apartment Name");
            aptPrice = (apartment.price ?? "0").toString();
            if (apartment.pictures != null && apartment.pictures is List && apartment.pictures.isNotEmpty) {
              firstImage = apartment.pictures.first.toString();
            }
          }
        }
        final String fullImageUrl = "$domainUrl/storage/$firstImage";

        String statusText = status.toUpperCase();
        Color statusColor = Colors.orange;

        if (status == "approved" || status == "confirmed") {
          statusText = isArabic ? "مقبول" : "APPROVED";
          statusColor = Colors.green;
        } else if (status == "canceled" || status == "cancelled") {
          statusText = isArabic ? "ملغي" : "CANCELED";
          statusColor = Colors.red;
        } else if (status == "pending") {
          statusText = isArabic ? "قيد الانتظار" : "PENDING";
          statusColor = Colors.orange;
        }

        Color statusBg = statusColor.withOpacity(0.1);

        return Card(
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    fullImageUrl, width: 90, height: 90, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(width: 90, height: 90, color: Colors.grey.shade200, child: const Icon(Icons.broken_image, color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(aptName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        isArabic ? "من: $startDate\nإلى: $endDate" : "From: $startDate\nTo: $endDate",
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(8)),
                            child: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                          Text(
                            isArabic ? "$aptPrice ل.س" : "$aptPrice S.Y",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}