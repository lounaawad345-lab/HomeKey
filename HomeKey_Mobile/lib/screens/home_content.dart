import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Basic/dio_factory.dart';
import '../bloc/all_apartments_cubit.dart';
import '../bloc/all_apartments_state.dart';
import '../bloc/filter_cubit.dart';
import '../bloc/filter_state.dart';
import '../bloc/theme_cubit.dart';
import '../data/models/ApartmentModel.dart';
import 'apartment_details_screen.dart';
import 'filter_screen.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const Color myPink = Color(0xFFF8BBD0);

    return Column(
      children: [
        _buildSearchBar(context, myPink, isArabic),

        Expanded(
          child: BlocBuilder<FilterCubit, FilterState>(
            builder: (context, filterState) {

              if (filterState is FilterLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: myPink),
                );
              }

              if (filterState is FilterError) {
                return _buildErrorWidget(
                  filterState.errorMessage,
                  context,
                  myPink,
                  isArabic,
                  isFilterError: true,
                );
              }

              if (filterState is FilterSuccess) {
                if (filterState.apartments.isEmpty) {
                  return _buildEmptyState(context, myPink, isArabic, isFilterEmpty: true);
                }

                return _buildApartmentsGrid(
                  apartments: filterState.apartments,
                  myPink: myPink,
                  isArabic: isArabic,
                  onRefresh: () async {
                    context.read<AllApartmentsCubit>().getApartments();
                    context.read<FilterCubit>().emit(FilterInitial());
                  },
                );
              }

              return BlocBuilder<AllApartmentsCubit, ApartmentState>(
                builder: (context, allState) {
                  if (allState is ApartmentLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: myPink),
                    );
                  }

                  if (allState is ApartmentSuccess) {
                    if (allState.apartments.isEmpty) {
                      return _buildEmptyState(context, myPink, isArabic);
                    }

                    return _buildApartmentsGrid(
                      apartments: allState.apartments,
                      myPink: myPink,
                      isArabic: isArabic,
                      onRefresh: () async {
                        await context.read<AllApartmentsCubit>().getApartments();
                      },
                    );
                  }

                  if (allState is ApartmentError) {
                    return _buildErrorWidget(allState.message, context, myPink, isArabic);
                  }

                  return _buildEmptyState(context, myPink, isArabic);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildApartmentsGrid({
    required List<ApartmentModel> apartments,
    required Color myPink,
    required bool isArabic,
    required Future<void> Function() onRefresh,
  }) {
    return RefreshIndicator(
      color: myPink,
      onRefresh: onRefresh,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 0.7,
        ),
        itemCount: apartments.length,
        itemBuilder: (context, index) {
          return _buildGridCard(apartments[index], myPink, context, isArabic);
        },
      ),
    );
  }

  Widget _buildGridCard(ApartmentModel apartment, Color myPink, BuildContext context, bool isArabic) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final Dio dio = DioFactory.getDio();
    final String baseUrl = dio.options.baseUrl;
    final String domainUrl = baseUrl.replaceAll('/api/', '');
    String firstImage = "";
    if (apartment.pictures != null && apartment.pictures!.isNotEmpty) {
      firstImage = apartment.pictures!.first;
    }
    final String fullImageUrl = "$domainUrl/storage/$firstImage";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ApartmentDetailsScreen(apartment: apartment),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Image.network(
                  fullImageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.broken_image, color: Colors.grey, size: 40);
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        apartment.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        isArabic ? "${apartment.price} ل.س" : "${apartment.price} \$",
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.king_bed_outlined, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            isArabic ? "${apartment.rooms} غرف" : "${apartment.rooms} Rooms",
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, Color myPink, bool isArabic) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(15),
              ),
              child: TextField(
                decoration: InputDecoration(
                  icon: const Icon(Icons.search, color: Colors.grey),
                  hintText: isArabic ? "ابحث عن إقامات..." : "Search for stays...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: myPink.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FilterScreen()),
                );
              },
              icon: Icon(Icons.tune, color: Colors.pink[300]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, Color myPink, bool isArabic, {bool isFilterEmpty = false}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.home_work_outlined, size: 80, color: myPink.withOpacity(0.5)),
          const SizedBox(height: 15),
          Text(
              isFilterEmpty
                  ? (isArabic ? "لا توجد شقق تطابق هذا السعر" : "No apartments matches this price")
                  : (isArabic ? "لم يتم العثور على شقق" : "No apartments found"),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              if (isFilterEmpty) {
                context.read<FilterCubit>().emit(FilterInitial());
              } else {
                context.read<AllApartmentsCubit>().getApartments();
              }
            },
            child: Text(
              isFilterEmpty
                  ? (isArabic ? "مسح التصفية" : "Clear Filter")
                  : (isArabic ? "إعادة المحاولة" : "Try Refreshing"),
              style: TextStyle(color: myPink),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String message, BuildContext context, Color myPink, bool isArabic, {bool isFilterError = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: myPink),
              onPressed: () {
                if (isFilterError) {
                  context.read<FilterCubit>().emit(FilterInitial());
                } else {
                  context.read<AllApartmentsCubit>().getApartments();
                }
              },
              child: Text(
                isFilterError
                    ? (isArabic ? "العودة لكل الشقق" : "Back to All Apartments")
                    : (isArabic ? "إعادة المحاولة" : "Retry"),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}