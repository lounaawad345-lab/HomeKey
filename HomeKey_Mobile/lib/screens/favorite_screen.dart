import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Basic/dio_factory.dart';
import '../bloc/favorite_cubit.dart';
import '../bloc/favorite_state.dart';
import '../bloc/theme_cubit.dart';

class Favoritescreen extends StatelessWidget {
  const Favoritescreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const Color darkPink = Color(0xFFF06292);
    const Color myPink = Color(0xFFF8BBD0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.pink.shade50,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isArabic ? "المفضلة" : "My Favorites",
          style: const TextStyle(color: darkPink, fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocConsumer<FavoriteCubit, FavoriteState>(
        listener: (context, state) {
          if (state is FavoriteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
          if (state is FavoriteError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is FavoriteLoading) {
            return const Center(child: CircularProgressIndicator(color: darkPink));
          }

          if (state is FavoriteFetchedSuccess) {
            if (state.favorites.isEmpty) {
              return Center(child: Text(isArabic ? "لا توجد شقق في المفضلة" : "No apartments in favorites"));
            }
            return ListView.builder(
              padding: const EdgeInsets.only(top: 10),
              itemCount: state.favorites.length,
              itemBuilder: (context, index) {
                return _buildFavoriteItem(context, state.favorites[index], myPink, isArabic);
              },
            );
          }

          if (state is FavoriteError) {
            return Center(child: Text(state.error, style: const TextStyle(color: Colors.red)));
          }

          return Center(child: Text(isArabic ? "يرجى تحميل البيانات" : "Please load data"));
        },
      ),
    );
  }

  Widget _buildFavoriteItem(BuildContext context, dynamic item, Color myPink, bool isArabic) {
    final Dio dio = DioFactory.getDio();
    final String baseUrl = dio.options.baseUrl;
    final String domainUrl = baseUrl.replaceAll('/api/', '');
    final Map<String, dynamic> apartment = item['appartment'];

    final List<dynamic> pictures = apartment['pictures'] ?? [];
    final String picturePath = pictures.isNotEmpty ? pictures[0] : '';
    final String fullImageUrl = "$domainUrl/storage/$picturePath";

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: isArabic
                ? const BorderRadius.only(topRight: Radius.circular(15), bottomRight: Radius.circular(15))
                : const BorderRadius.only(topLeft: Radius.circular(15), bottomLeft: Radius.circular(15)),
            child: Image.network(
              fullImageUrl,
              width: 110,
              height: 110,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(
                    width: 110, height: 110, color: Colors.grey.shade200,
                    child: const Icon(Icons.apartment, color: Colors.grey),
                  ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    apartment['name'] ?? (isArabic ? "غير معروف" : "Unknown"),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isArabic ? "${apartment['price'] ?? '0'} ل.س" : "${apartment['price'] ?? '0'} S.Y",
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: myPink,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        isArabic ? "احجز الآن" : "Book Now",
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              final apartmentData = item['appartment'];
              if (apartmentData != null && apartmentData['name'] != null) {
                String name = apartmentData['name'];
                context.read<FavoriteCubit>().removeFromFavorite(name);
              }
            },
          )
        ],
      ),
    );
  }
}