import 'package:delivery/features/rate_and_complaint_feature/logic/cubit/rating_cubit.dart';
import 'package:delivery/features/rate_and_complaint_feature/logic/repo/rating_repo.dart';
import 'package:delivery/features/drawer/my_account/screens/language/cubit/language_cubit.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_initializer.dart';
import 'core/battery/cubit/battery_cubit.dart';
import 'core/helpers/hive_helper.dart';
import 'core/services/fcm_background_handler.dart';
import 'core/services/notification_service.dart';
import 'core/Network/Network_connection/cubit/network_cubit.dart';
import 'core/utils/app_colors.dart';
import 'core/widgets/network_listener_wrapper.dart';
import 'features/auth_feature/basic_auth/logic/cubit/auth_cubit.dart';
import 'features/auth_feature/basic_auth/logic/repo/auth_repo.dart';
import 'features/drawer/my_account/screens/language/cubit/language_state.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with options - wrap in try-catch to prevent double initialization
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase already initialized - this is okay
    print('Firebase already initialized: $e');
  }

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await Hive.initFlutter();
  await initializeHiveBoxes();

  initializeSocket();

  await initializeNotifications();

  await promptLocationPermission();

  final networkCubit = NetworkCubit();
  final batteryCubit = BatteryCubit();
  initializeNetworkInterceptor(networkCubit);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: networkCubit),
        BlocProvider.value(value: batteryCubit),
        BlocProvider(create: (_) => LanguageCubit()..loadSavedLanguage()),
        BlocProvider(create: (_) => AuthCubit(AuthRepo())),
        BlocProvider(create: (_) => RatingCubit(RatingRepo())),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, languageState) {
        Locale currentLocale = const Locale('ar');

        if (languageState is LanguageChanged) {
          currentLocale = languageState.locale;
        } else {
          final savedLang = HiveHelper.getLanguage();
          if (savedLang != null) {
            currentLocale = Locale(savedLang);
          }
        }

        return ScreenUtilInit(
          designSize: const Size(393, 852),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: "Doghry Delivery",
            theme: ThemeData(
              fontFamily: 'Poppins',
              appBarTheme: const AppBarTheme(
                backgroundColor: AppColors.backgroundColor,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
              ),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryColor,
              ),
              useMaterial3: true,
              scaffoldBackgroundColor: AppColors.backgroundColor,
            ),
            locale: currentLocale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
            ],
            routerConfig: AppRoutes.router,
            builder: (context, child) {
              // Set up notification tap callback to navigate to splash screen
              NotificationService().onNotificationTap = (route, extra) {
                AppRoutes.router.go(route);
              };

              return NetworkListenerWrapper(
                child: child ?? const SizedBox.shrink(),
              );
            },
          ),
        );
      },
    );
  }
}
