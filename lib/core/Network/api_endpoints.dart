class ApiEndpoints {
  // Base URL - Update this with your actual API base URL
  static const String baseUrl = 'https://doghri.sedataxi.com/api/v1/';
  // socket base url
  static const String socketBaseUrl = 'https://doghri.sedataxi.com';

  // Authentication endpoints
  static const String login = 'auth/common/signin';
  static const String verifyOtp = 'auth/common/activate';
  static const String resendOtp = 'auth/common/resend-code';
  static const String sendResetPassOtp = 'auth/common/forget-password';
  static const String resetPassword = 'auth/common/reset-password';
  static const String logout = 'users/signout';
  static const String deleteAccount = 'users/delete';
  static const String changePassword = 'users/change-password';



  // Profile endpoints
  static const String getProfile = '/delivery/personal-info';
  static const String changeLanguage = 'users/change-language';

  // update profile endpoints
  static const String updateProfile = '/delivery/personal-info';

  // Chat endpoints
  static const String listConversations = 'chats/get-all';
  static const String getChats = 'chats/get-all';
  static const String getMessages = 'chats/get-messages';
  static String sendMedia = 'chats/send-media';


  // payments endpoints
  static const String getWalletBalance = 'wallet/balance';
  static const String rechargeBalance = 'payment/init';
  static const String getTransactions = 'wallet/transactions';
  static const String moneyWithdrawal = 'withdrawal/create-request';
  static const String getWithdrawalMethods = 'withdrawal/methods';


  // rete and complaint endpoints
  static const String submitRating = 'review/create';
  static const String submitComplaint = 'complaint/create';

  // trips endpoints
  static  String getTripsHistory({
    required int page,
    required String search}) => 'trip/history?page=$page&limit=15&search=$search';

  // cancel trip reasons endpoints
  static const String getCancelTripReasons = 'trip/cancel-reasons';
  // info screens endpoints
  static  String getAbout({required String type}) => 'users/policy?type=$type';
  static const String contactUs = 'contact-us/create';
  static const String getProblemTypes = 'contact-us/problems';
  static const String getNotifications = 'users/notifications';

}
