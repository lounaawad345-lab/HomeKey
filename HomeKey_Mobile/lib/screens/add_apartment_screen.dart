import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:project1/bloc/all_apartments_cubit.dart';

import '../bloc/add_apartment_cubit.dart';
import '../bloc/add_apartment_state.dart';
import '../bloc/city_cubit.dart';
import '../bloc/city_state.dart';
import '../bloc/governorate_cubit.dart';
import '../bloc/governorate_state.dart';
import '../bloc/theme_cubit.dart';

class AddApartmentScreen extends StatefulWidget {
  const AddApartmentScreen({super.key});

  @override
  State<AddApartmentScreen> createState() => _AddApartmentScreenState();
}

class _AddApartmentScreenState extends State<AddApartmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();

  int _totalRooms = 1;
  int? _selectedGovernorateId;
  int? _selectedCityId;
  List<XFile> _images = [];

  @override
  void initState() {
    super.initState();
    context.read<GovernorateCubit>().getGovernorates();
  }

  void _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> selected = await picker.pickMultiImage();

    if (selected.isNotEmpty) {
      setState(() {
        if (_images.length + selected.length <= 5) {
          _images.addAll(selected);
        } else {
          int spaceLeft = 5 - _images.length;
          if (spaceLeft > 0) {
            _images.addAll(selected.take(spaceLeft));
          }
        }
      });
    }
  }

  void _showConfirmationDialog(bool isArabic) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isArabic ? "تأكيد الإضافة" : "Add confirmation"),
          content: Text(isArabic ? "هل أنت متأكد من أنك تريد إضافة هذه الشقة؟" : "Are you sure you want to add this apartment?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isArabic ? "إلغاء" : "cancel", style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF8BBD0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(context);
                _executeSubmit(isArabic);
              },
              child: Text(isArabic ? "تأكيد" : "confirm", style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _executeSubmit(bool isArabic) {
    if (_selectedGovernorateId == null || _selectedCityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabic ? "الرجاء اختيار المحافظة والمدينة" : "Please choose the governorate and the city")),
      );
      return;
    }

    final List<String> imagePaths = _images.map((e) => e.path).toList();
    context.read<AddApartmentCubit>().uploadApartment(
      imagePaths: imagePaths,
      name: _nameController.text,
      price: _priceController.text,
      rooms: _totalRooms.toString(),
      city_id: _selectedCityId.toString(),
      governorate_id: _selectedGovernorateId.toString(),
      descreption: _descController.text,
      location: _locationController.text,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

    const Color primaryColor = Color(0xFFF8BBD0);
    const Color fieldColor = Color(0xFFF2F0F0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.pink.shade50,
        elevation: 0,
        title: Center(
          child: Text(
            isArabic ? "إضافة شقة" : "Add Apartment",
            style: TextStyle(color: Colors.pink[300], fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: BlocConsumer<AddApartmentCubit, AddApartmentStates>(
        listener: (context, state) {
          if (state is AddApartmentSuccess) {
            context.read<AllApartmentsCubit>().getApartments();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isArabic ? "تم إضافة الشقة بنجاح!" : "Apartment Added Successfully!"),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushNamedAndRemoveUntil('home', (route) => false);
          } else if (state is AddApartmentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? "قم بإدراج عقارك" : "List your property",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isArabic ? "شارك مساحتك مع العالم وابدأ في الكسب الآن." : "Share your space with the world and start earning.",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),

                  Text(
                    isArabic ? "صور العقار" : "PROPERTY PHOTOS",
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(color: fieldColor, borderRadius: BorderRadius.circular(20)),
                          child: _images.isEmpty
                              ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt, color: primaryColor, size: 30),
                              const SizedBox(height: 5),
                              Text(
                                isArabic ? "الصورة الأساسية" : "MAIN PHOTO",
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          )
                              : ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(File(_images[0].path), fit: BoxFit.cover),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(4, (index) {
                            int currentIdx = index + 1;
                            bool hasImage = _images.length > currentIdx;
                            return GestureDetector(
                              onTap: _pickImages,
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: fieldColor,
                                  borderRadius: BorderRadius.circular(12),
                                  image: hasImage
                                      ? DecorationImage(
                                    image: FileImage(File(_images[currentIdx].path)),
                                    fit: BoxFit.cover,
                                  )
                                      : null,
                                ),
                                child: hasImage ? null : const Icon(Icons.add, color: Colors.grey, size: 20),
                              ),
                            );
                          }),
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 25),
                  _buildLabel(isArabic ? "اسم العقار" : "Property Name"),
                  _buildTextField(
                    _nameController,
                    isArabic ? "مثال: لوفت حضري بسيط" : "e.g. Minimalist Urban Loft",
                    fieldColor,
                    isArabic,
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel(isArabic ? "المدينة" : "City"),
                            BlocBuilder<CityCubit, CityStates>(
                              builder: (context, state) {
                                List<dynamic> cities = [];
                                if (state is CitySuccess) {
                                  cities = state.cities;
                                }
                                return DropdownButtonFormField<int>(
                                  isExpanded: true,
                                  value: _selectedCityId,
                                  hint: Text(
                                    state is CityLoading
                                        ? (isArabic ? "جاري التحميل..." : "Loading...")
                                        : (isArabic ? "اختر المدينة" : "Select City"),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: fieldColor,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                                  ),
                                  items: cities.map((city) => DropdownMenuItem<int>(
                                    value: city['id'],
                                    child: Text(city['name'].toString()),
                                  )).toList(),
                                  onChanged: (val) => setState(() => _selectedCityId = val),
                                  validator: (value) => value == null ? (isArabic ? 'مطلوب' : 'Wanted') : null,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel(isArabic ? "المحافظة" : "Governorate"),
                            BlocBuilder<GovernorateCubit, GovernorateState>(
                              builder: (context, state) {
                                List<dynamic> govs = (state is GovernorateSuccess) ? state.governorates : [];
                                return DropdownButtonFormField<int>(
                                  isExpanded: true,
                                  value: _selectedGovernorateId,
                                  hint: Text(isArabic ? "اختر" : "Select", style: const TextStyle(fontSize: 14)),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: fieldColor,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                                  ),
                                  items: govs.map((gov) => DropdownMenuItem<int>(
                                    value: gov['id'],
                                    child: Text(gov['name'].toString()),
                                  )).toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedGovernorateId = val;
                                      _selectedCityId = null;
                                    });
                                    context.read<CityCubit>().fetchCities(val!);
                                  },
                                  validator: (value) => value == null ? (isArabic ? 'مطلوب' : 'Wanted') : null,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),
                  _buildLabel(isArabic ? "العنوان بالتفصيل" : "Street Address"),
                  _buildTextField(
                    _locationController,
                    isArabic ? "العنوان بالتفصيل..." : "Detailed address...",
                    fieldColor,
                    isArabic,
                  ),

                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(isArabic ? "السعر لكل ليلة" : "PRICE PER NIGHT"),
                              _buildTextField(_priceController, "\$ 0.00", fieldColor, isArabic, isNumber: true),
                            ],
                          )),
                      const SizedBox(width: 15),
                      Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(isArabic ? "عدد الغرف" : "TOTAL ROOMS"),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: fieldColor, borderRadius: BorderRadius.circular(15)),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                        onPressed: () => setState(() => _totalRooms > 1 ? _totalRooms-- : null),
                                        icon: const Icon(Icons.remove_circle_outline, size: 22)),
                                    Text("$_totalRooms", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    IconButton(
                                        onPressed: () => setState(() => _totalRooms++),
                                        icon: const Icon(Icons.add_circle, color: primaryColor, size: 22)),
                                  ],
                                ),
                              )
                            ],
                          )),
                    ],
                  ),

                  const SizedBox(height: 15),
                  _buildLabel(isArabic ? "الوصف" : "Description"),
                  _buildTextField(
                    _descController,
                    isArabic ? "تفاصيل العقار..." : "Property details...",
                    fieldColor,
                    isArabic,
                    maxLines: 4,
                  ),

                  const SizedBox(height: 40),

                  Center(
                    child: state is AddApartmentLoading
                        ? const CircularProgressIndicator(color: primaryColor)
                        : SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            if (_images.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(isArabic ? "يجب إضافة صور أولاً" : "You must add images first")),
                              );
                              return;
                            }
                            _showConfirmationDialog(isArabic);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: Text(
                          isArabic ? "إنشاء إعلان العقار" : "Create Property Listing",
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 5, right: 5),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hint,
      Color color,
      bool isArabic, {
        bool isNumber = false,
        int maxLines = 1,
      }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        filled: true,
        fillColor: color,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
      validator: (value) => (value == null || value.isEmpty)
          ? (isArabic ? 'هذا الحقل مطلوب' : 'This field is required')
          : null,
    );
  }
}