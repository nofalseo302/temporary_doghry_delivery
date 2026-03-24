import 'package:delivery/features/drawer/my_account/screens/language/screen/change_language_screen.dart';
import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';
import 'package:delivery/features/drawer/wallet_feature/view/screen/money_withdrawal_screen.dart';
import 'package:delivery/features/drawer/wallet_feature/view/screen/recharge_wallet_screen.dart';
import 'package:delivery/features/home/view/screen/home_screen.dart';
import 'package:delivery/features/drawer/my_account/screens/change_password_screen.dart';
import 'package:delivery/features/drawer/my_account/screens/language/screen/change_language_screen.dart';
import 'package:delivery/features/drawer/my_account/screens/account_info_screen.dart';
import 'package:delivery/features/drawer/info_screens/screens/about_us_screen.dart';
import 'package:delivery/features/drawer/info_screens/screens/privacy_policy_screen.dart';
import 'package:delivery/features/drawer/info_screens/screens/terms_and_condition_screen.dart';
import 'package:delivery/features/home_delivery/screen/widget/bottom_bar.dart';
import 'package:delivery/features/my_orders/screen/my_orders.dart';
import 'package:delivery/features/my_orders/screen/order_payment_details.dart';
import 'package:delivery/features/splash_feature/view/screen/splash_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:delivery/features/drawer/wallet_feature/view/screen/all_transaction_screen.dart';
import 'package:delivery/features/splash_feature/view/screen/onboarding.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:delivery/features/home/view/widget/journey_success_pay_screen.dart';
import 'package:delivery/features/home/data/models/trip_ended_model.dart';
import 'package:delivery/features/drawer/chat_feature/view/screen/chat_list_screen.dart';
import 'package:delivery/features/drawer/chat_feature/view/screen/messages_screen.dart';
import 'package:delivery/features/drawer/info_screens/screens/contact_us_screen.dart';
import 'package:delivery/features/drawer/my_trip/view/screen/my_trip_details_screen.dart';
import 'package:delivery/features/drawer/my_trip/view/screen/my_trip_screen.dart';
import 'package:delivery/features/drawer/info_screens/screens/notification_screen.dart';
import 'package:delivery/features/drawer/wallet_feature/view/screen/wallet_screen.dart';

// Cubit and Repo imports
import 'package:delivery/features/drawer/chat_feature/logic/cubit/chat_cubit.dart';
import 'package:delivery/features/drawer/chat_feature/logic/repo/chat_repo.dart';
import 'package:delivery/features/drawer/my_trip/logic/cubit/my_trips_cubit.dart';
import 'package:delivery/features/drawer/my_trip/logic/repo/my_trips_repo.dart';
import 'package:delivery/features/drawer/info_screens/logic/cubit/info_screens_cubit.dart';
import 'package:delivery/features/drawer/info_screens/logic/repo/info_screens_repo.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/balance_cubit/balance_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/repo/wallet_repo.dart';
import 'package:delivery/features/drawer/my_account/logic/cubit/my_account_cubit.dart';
import 'package:delivery/features/drawer/my_account/logic/repo/my_account_repo.dart';

import '../features/auth_feature/basic_auth/screens/forget_password_screen.dart';
import '../features/auth_feature/basic_auth/screens/login_screen.dart';
import '../features/auth_feature/basic_auth/screens/reset_password_screen.dart';
import '../features/auth_feature/basic_auth/screens/verify_otp_screen.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: Routes.splash,
    routes: [
      // Initial routes (no cubits needed)
      GoRoute(path: Routes.splash, builder: (context, state) => MainLayoutScreen()),
      // GoRoute(
      //   path: Routes.onBoarding,
      //   builder: (context, state) => const OnBoardingScreen(),
      // ),

      // Auth routes
      GoRoute(
        path: Routes.login,
        builder: (context, state) => LoginScreen(),
      ), GoRoute(
        path: Routes.orderPaymentDetails,
        builder: (context, state) => OrderPaymentDetails(),
      ), GoRoute(
        path: Routes.myOrders,
        builder: (context, state) => MyOrdersScreen(),
      ),

      GoRoute(
        path: Routes.bottomBar,
        builder: (context, state) => const MainLayoutScreen(),
      ),
      GoRoute(
        path: Routes.verifyOtp,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return VerifyOtpScreen(
            isForgetPassword: extra?['isForgetPassword'] ?? false,
            phone: extra?['phone'],
          );
        },
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final phone = extra?['phone'] ?? '';
          return ResetPasswordScreen(phone: phone);
        },
      ),
      GoRoute(
        path: Routes.forgetPassword,
        builder: (context, state) => ForgetPasswordScreen(),
      ),

      // Home - ChatCubit needed for arrived_sheet, MyAccountCubit needed for logout
      GoRoute(
        path: Routes.home,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ChatCubit(ChatRepo())),
            BlocProvider(create: (_) => MyAccountCubit(MyAccountRepo())),
          ],
          child: const HomeScreen(),
        ),
      ),

      // Trips routes - MyTripsCubit
      GoRoute(
        path: Routes.myTrip,
        builder: (context, state) => BlocProvider(
          create: (_) => MyTripsCubit(MyTripsRepo()),
          child: const MyTripScreen(),
        ),
      ),
      GoRoute(
        path: Routes.myTripDetails,
        builder: (context, state) {
          final trip = state.extra as TripsModel;
          return BlocProvider(
            create: (_) => MyTripsCubit(MyTripsRepo()),
            child: MyTripDetailsScreen(trip: trip),
          );
        },
      ),

      // Chat routes - ChatCubit
      GoRoute(
        path: Routes.chatList,
        builder: (context, state) => BlocProvider(
          create: (_) => ChatCubit(ChatRepo()),
          child: const ChatListScreen(),
        ),
      ),
      GoRoute(
        path: Routes.chat,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return BlocProvider(
            create: (_) => ChatCubit(ChatRepo()),
            child: MessagesScreenUI(
              tripId: extra?['tripId'] ?? '',
              chatRoomId: extra?['chatRoomId'],
              customerName: extra?['customerName'],
              customerImage: extra?['customerImage'],
            ),
          );
        },
      ),

      // Info Screens routes - InfoScreensCubit
      GoRoute(
        path: Routes.contactUs,
        builder: (context, state) => BlocProvider(
          create: (_) => InfoScreensCubit(InfoScreensRepo()),
          child: const ContactUsScreenUI(),
        ),
      ),
      GoRoute(
        path: Routes.aboutUsServicesScreen,
        builder: (context, state) => BlocProvider(
          create: (_) => InfoScreensCubit(InfoScreensRepo()),
          child: const AboutUsServicesScreenUI(),
        ),
      ),
      GoRoute(
        path: Routes.privacyPolicyScreen,
        builder: (context, state) => BlocProvider(
          create: (_) => InfoScreensCubit(InfoScreensRepo()),
          child: const PrivacyPolicyScreenUI(),
        ),
      ),
      GoRoute(
        path: Routes.termsAndConditions,
        builder: (context, state) => BlocProvider(
          create: (_) => InfoScreensCubit(InfoScreensRepo()),
          child: const TermsAndConditionScreenUI(),
        ),
      ),
      GoRoute(
        path: Routes.notification,
        builder: (context, state) => BlocProvider(
          create: (_) => InfoScreensCubit(InfoScreensRepo()),
          child: const NotificationScreen(),
        ),
      ),

      // Wallet routes - WalletCubit + BalanceCubit
      GoRoute(
        path: Routes.walletScreen,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => WalletCubit(WalletRepo())),
            BlocProvider(create: (_) => BalanceCubit(WalletRepo())),
          ],
          child: const WalletScreen(),
        ),
      ), GoRoute(
        path: Routes.withdrawScreen,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => WalletCubit(WalletRepo())),
            BlocProvider(create: (_) => BalanceCubit(WalletRepo())),
          ],
          child: const MoneyWithdrawalScreen(),
        ),
      ),
      GoRoute(
        path: Routes.rechargeWalletScreen,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => WalletCubit(WalletRepo())),
            BlocProvider(create: (_) => BalanceCubit(WalletRepo())),
          ],
          child: const RechargeWalletScreen(),
        ),
      ),
      GoRoute(
        path: Routes.allTransactionsScreen,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => WalletCubit(WalletRepo())),
            BlocProvider(create: (_) => BalanceCubit(WalletRepo())),
          ],
          child: const AllTransactionsScreenUI(),
        ),
      ),
      GoRoute(
        path: Routes.editPasswordScreen,
        builder: (context, state) => BlocProvider(
          create: (_) => MyAccountCubit(MyAccountRepo()),
          child: const EditPasswordScreen(),
        ),
      ),
      GoRoute(
        path: Routes.editProfileScreen,
        builder: (context, state) => BlocProvider(
          create: (_) => MyAccountCubit(MyAccountRepo()),
          child: const EditProfileScreenUI(),
        ),
      ),

      // Language screen (LanguageCubit is global, but can be provided here if needed)
      GoRoute(
        path: Routes.changeLanguageScreen,
        builder: (context, state) {
          final isFromOnboarding = state.extra as bool? ?? false;
          return ChangeLanguageScreen(
            isFromOnboarding: isFromOnboarding,
          );
        },
      ),

      // Journey Success (no cubits needed)
      GoRoute(
        path: Routes.successJourney,
        builder: (context, state) {
          final tripEndedData = state.extra as TripEndedModel?;
          return JourneySuccessPayScreen(tripEndedData: tripEndedData);
        },
      ),
    ],
  );
}
