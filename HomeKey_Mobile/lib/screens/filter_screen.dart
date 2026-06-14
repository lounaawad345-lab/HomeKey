import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/city_cubit.dart';
import '../bloc/city_state.dart';
import '../bloc/filter_cubit.dart';
import '../bloc/governorate_cubit.dart';
import '../bloc/governorate_state.dart';
import '../bloc/theme_cubit.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CityCubit>().fetchCities(0);
    context.read<GovernorateCubit>().getGovernorates();
  }
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _roomsController = TextEditingController();

  String? selectedProvinceId;
  String? selectedCityId;
  String? selectedRooms ;
  bool isManualRooms = false;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const Color myPink = Color(0xFFF8BBD0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.pink.shade50,
        centerTitle: true,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
            isArabic ? "الفلاتر" : "Filters",
            style: TextStyle(color: Colors.pink[300], fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(
                isArabic ? "نطاق السعر" : "PRICE RANGE",
                isArabic ? "ابحث عن إقامات تناسب ميزانيتك" : "Find stays within your budget"
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      isArabic ? "الحد الأقصى للسعر" : "MAXIMUM PRICE",
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.attach_money, color: myPink),
                      hintText: isArabic ? "أدخل السعر" : "Enter price",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _buildSectionTitle(
                isArabic ? "الموقع" : "LOCATION",
                isArabic ? "ما هي وجهتك؟" : "Where are you heading?"
            ),
            Text(
                isArabic ? "اختر المحافظة" : "SELECT PROVINCE",
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)
            ),
            const SizedBox(height: 10),

            BlocBuilder<GovernorateCubit, GovernorateState>(
              builder: (context, state) {
                List<dynamic> govs = (state is GovernorateSuccess) ? state.governorates : [];
                return _buildDropdownContainer(
                  icon: Icons.map_outlined,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedProvinceId,
                      hint: Text(isArabic ? "اختر المحافظة" : "Select Province"),
                      items: govs.map((gov) => DropdownMenuItem<String>(
                        value: gov['id'].toString(),
                        child: Text(gov['name'].toString()),
                      )).toList(),
                      onChanged: (val) {
                        setState(() {
                          selectedProvinceId = val;
                          selectedCityId = null;
                        });
                        context.read<CityCubit>().fetchCities(int.parse(val!));
                      },
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
            Text(
                isArabic ? "المدينة" : "CITY",
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)
            ),
            BlocBuilder<CityCubit, CityStates>(
              builder: (context, state) {
                List<dynamic> cities = (state is CitySuccess) ? state.cities : [];
                return _buildDropdownContainer(
                  icon: Icons.location_on_outlined,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedCityId,
                        hint: Text(
                          state is CityLoading
                              ? (isArabic ? "جاري تحميل المدن..." : "Loading cities...")
                              : (isArabic ? "اختر المدينة" : "Select City"),
                          style: const TextStyle(fontSize: 16),
                        ),
                        items: cities.map((city) =>
                            DropdownMenuItem<String>(
                              value: city['id'].toString(),
                              child: Text(city['name'].toString()),
                            )).toList(),
                        onChanged: cities.isEmpty ? null : (val) {
                          setState(() => selectedCityId = val);
                        }
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),

            _buildSectionTitle(
                isArabic ? "الغرف والأسرة" : "ROOMS & BEDS",
                isArabic ? "احتياجات محددة لإقامتك" : "Specific needs for your stay"
            ),
            Text(
                isArabic ? "غرف النوم" : "BEDROOMS",
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)
            ),
            const SizedBox(height: 10),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isManualRooms
                  ? _buildManualRoomsInput(isArabic)
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: ["Any", "1", "2", "3", "4+"].map((e) {
                  String displayLabel = e;
                  if (e == "Any" && isArabic) displayLabel = "الكل";
                  return GestureDetector(
                    onTap: () {
                      if (e == "4+") {
                        setState(() => isManualRooms = true);
                      } else {
                        setState(() {
                          selectedRooms = e;
                          _roomsController.clear();
                        });
                      }
                    },
                    child: _buildSelectableCircle(displayLabel, selectedRooms == e),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (selectedProvinceId != null) {
                    context.read<FilterCubit>().fetchFilteredApartmentsByGovernorate(
                      governorateId: selectedProvinceId!,
                    );
                    Navigator.pop(context);
                    return;
                  }
                  String finalRoomsCount = "";

                  if (isManualRooms && _roomsController.text.trim().isNotEmpty) {
                    finalRoomsCount = _roomsController.text.trim();
                  } else if (!isManualRooms && selectedRooms != null && selectedRooms != "Any") {
                    finalRoomsCount = selectedRooms!;
                  }

                  if (finalRoomsCount.isNotEmpty) {
                    context.read<FilterCubit>().fetchFilteredByRooms(
                      roomsCount: finalRoomsCount,
                    );
                    Navigator.pop(context);
                    return;
                  }
                  if (selectedCityId != null) {
                    context.read<FilterCubit>().fetchFilteredByCity(
                      cityId: selectedCityId!,
                    );
                    Navigator.pop(context);
                    return;
                  }

                  if (_priceController.text.trim().isNotEmpty) {
                    context.read<FilterCubit>().fetchFilteredApartmentsByPrice(
                      price: _priceController.text.trim(),
                    );
                    Navigator.pop(context);
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isArabic ? "الرجاء تحديد تصفية أولاً" : "Please select a filter first")),
                  );
                },
                icon: const Icon(Icons.tune, color: Colors.white),
                label: Text(
                    isArabic ? "تطبيق الفلاتر" : "Apply Filters",
                    style: const TextStyle(fontSize: 18, color: Colors.white)
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF1B2C3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Center(
              child: Text(
                  isArabic ? "1,248 عقار متاح" : "1,248 PROPERTIES AVAILABLE",
                  style: const TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.1)),
        Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDropdownContainer({required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(icon, color: Colors.pinkAccent.withOpacity(0.5)),
          const SizedBox(width: 15),
          Expanded(child: child),
          const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildSelectableCircle(String label, bool isSelected) {
    return Container(
      width: 60,
      height: 45,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFF1B2C3) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: Text(label,
            style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildManualRoomsInput(bool isArabic) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _roomsController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: isArabic ? "أدخل عدد الغرف (مثال: 16)" : "Enter number of rooms (e.g. 16)",
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              prefixIcon: const Icon(Icons.door_back_door_outlined, color: Colors.pinkAccent),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
            onChanged: (val) => selectedRooms = val,
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: () => setState(() => isManualRooms = false),
          icon: const Icon(Icons.close, color: Colors.redAccent),
        )
      ],
    );
  }
}