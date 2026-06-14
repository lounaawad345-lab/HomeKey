import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:project1/screens/add_apartment_screen.dart';
import 'package:project1/screens/bookings_screen.dart';
import 'package:project1/screens/filter_screen.dart';
import 'package:project1/screens/home_screen.dart';
import 'package:project1/screens/OnBoarding_screen.dart';
import 'package:project1/screens/SignUp_screen.dart';
import 'package:project1/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Basic/dio_factory.dart';
import 'bloc/add_apartment_cubit.dart';
import 'bloc/all_apartments_cubit.dart' hide ApartmentCubit;
import 'bloc/booking_cubit.dart';
import 'bloc/cancel_booking_cubit.dart';
import 'bloc/canceled_booking_cubit.dart';
import 'bloc/city_cubit.dart';
import 'bloc/current_booking_cubit.dart';
import 'bloc/delete_apartment_cubit.dart';
import 'bloc/edit_apartment_cubit.dart';
import 'bloc/edit_booking_cubit.dart';
import 'bloc/favorite_cubit.dart';
import 'bloc/fetch_bookings_cubit.dart';
import 'bloc/filter_cubit.dart';
import 'bloc/governorate_cubit.dart';
import 'bloc/locale_cubit.dart';
import 'bloc/login_cubit.dart';
import 'bloc/logout_cubit.dart';
import 'bloc/past_booking_cubit.dart';
import 'bloc/review_cubit.dart';
import 'bloc/sign_up_cubit.dart';
import 'bloc/theme_cubit.dart';
import 'components/app_theme.dart';
import 'data/Repository/ApartmentRepository.dart';
import 'data/Repository/BookingCancelRepository.dart';
import 'data/Repository/BookingFetchRepository.dart';
import 'data/Repository/BookingModifyRepository.dart';
import 'data/Repository/BookingRepository.dart';
import 'data/Repository/CanceledBookingRepository.dart';
import 'data/Repository/CityRepository.dart';
import 'data/Repository/CurrentBookingRepository.dart';
import 'data/Repository/FavoriteRepository.dart';
import 'data/Repository/FilterRepository.dart';
import 'data/Repository/GovernorateRepository.dart';
import 'data/Repository/PastBookingRepository.dart';
import 'data/Repository/auth_repository.dart';
import 'data/Repository/review_repository.dart';
import 'data/services/ApartmentService.dart';
import 'data/services/AuthService.dart';
import 'data/services/BookingCancelService.dart';
import 'data/services/BookingModifyService.dart';
import 'data/services/CanceledBookingService.dart';
import 'data/services/CurrentBookingService.dart';
import 'data/services/FavoriteService.dart';
import 'data/services/PastBookingService.dart';
import 'data/services/review_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
   MyApp({super.key, required this.prefs});



  final apartmentRepository = ApartmentRepository(ApartmentService());
  final authRepository = AuthRepository();
  final bookingFetchRepository = BookingFetchRepository();

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: apartmentRepository),
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: bookingFetchRepository),
        RepositoryProvider(create: (context) => BookingModifyRepository(BookingModifyService())),
        RepositoryProvider(create: (context) => BookingCancelRepository(BookingCancelService())),
        RepositoryProvider(create: (context) => CurrentBookingRepository(CurrentBookingService())),
        RepositoryProvider(create: (context) => PastBookingRepository(PastBookingService()),),
        RepositoryProvider(create: (context) => CanceledBookingRepository(CanceledBookingService()),),
        RepositoryProvider(create: (context) => ReviewRepository(ReviewService(DioFactory.getDio()))),
        RepositoryProvider(create: (context) => FavoriteRepository(FavoriteService(DioFactory.getDio()))),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(create: (context) => LocaleCubit()),
          BlocProvider(create: (context) => ThemeCubit(prefs: prefs)),
          BlocProvider(create: (context) => LoginCubit()),
          BlocProvider(create: (context) => SignUpCubit()),
          BlocProvider(create: (context) => AddApartmentCubit(context.read<ApartmentRepository>())),
          BlocProvider(create: (context) => EditApartmentCubit(context.read<ApartmentRepository>())),
          BlocProvider(create: (context) => DeleteApartmentCubit(context.read<ApartmentRepository>())),
          BlocProvider(create: (context) => AllApartmentsCubit(context.read<ApartmentRepository>())..getApartments(),),
          BlocProvider(create: (context) => LogoutCubit(AuthService())),
          BlocProvider(create: (context) => GovernorateCubit(GovernorateRepository())..getGovernorates()),
          BlocProvider(create: (context) => CityCubit(CityRepository())),
          BlocProvider(create: (context) => FilterCubit(FilterRepository()),),
          BlocProvider(create: (context) => BookingCubit(BookingRepository()),),
          BlocProvider(create: (context) => FetchBookingsCubit(context.read<BookingFetchRepository>()),),
          BlocProvider(create: (context) => EditBookingCubit(context.read<BookingModifyRepository>())),
          BlocProvider(create: (context) => CancelBookingCubit(context.read<BookingCancelRepository>())),
          BlocProvider(create: (context) => CurrentBookingCubit(context.read<CurrentBookingRepository>())..getCurrentBookings()),
          BlocProvider(create: (context) => PastBookingCubit(context.read<PastBookingRepository>())..getPastBookings(),),
          BlocProvider(create: (context) => CanceledBookingCubit(context.read<CanceledBookingRepository>())..getCanceledBookings(),),
          BlocProvider(create: (context) => ReviewCubit(context.read<ReviewRepository>(), prefs),),
          BlocProvider(create: (context) => FavoriteCubit(context.read<FavoriteRepository>(), prefs)..getFavorites(),),
        ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return BlocBuilder<LocaleCubit, Locale>(
                builder: (context, locale) {
                  return MaterialApp(
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: themeMode,

                    locale: locale,
                    supportedLocales: const [
                      Locale('en'),
                      Locale('ar'),
                    ],
                    localizationsDelegates: const [
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],

                    home: OnboardingScreen(),
                    routes: {
                      'login': (context) => login(),
                      'Signup': (context) => SignUpScreen(),
                      'home': (context) => HomeScreen(),
                      'add_apartment': (context) => AddApartmentScreen(),
                      'filter': (context) => FilterScreen(),
                      'my_bookings': (context) => const BookingsScreen(),
                    },
                  );
                },
              );
            },
          ),
          ));
  }
}