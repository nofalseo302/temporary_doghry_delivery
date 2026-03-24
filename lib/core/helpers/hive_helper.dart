import 'dart:convert';
import 'package:hive_flutter/adapters.dart';
import '../../features/auth_feature/basic_auth/logic/models/login_data.dart';

class HiveHelper {
  // ========== Box Names ==========
  static const String onboardingBox = 'onboarding_box';
  static const String tokenBox = 'auth_box';
  static const String phoneBox = 'phone_box';
  static const String driverIdBox = 'driverId_box';
  static const String profileBox = 'profile_box';
  static const String languageBox = 'language_box';
  static const String socketBox = 'socket_box';
  static const String availabilityBox = 'availability_box';
  static const String tripBox = 'trip_box';

  // ========== Keys ==========
  // Onboarding
  static const String onboardingKey = 'onboarding';

  // Auth
  static const String tokenKey = 'token';
  static const String phoneKey = 'phone';
  static const String idKey = 'Driver_id';

  // Profile
  static const String profileKey = 'profile';

  // Language
  static const String languageKey = 'app_language';

// Socket
  static const String socketKey = 'socket_status';
  static const String availabilityKey = 'driver_availability';

  // Trip
  static const String currentTripKey = 'current_trip';
  static const String tripStateKey = 'trip_state';
  static const String hasArrivedKey = 'has_arrived_at_pickup';

  // ----------------- Onboarding -----------------

  static Future<void> setOnboardingViewed() async {
    final box = Hive.box(onboardingBox);
    await box.put(onboardingKey, true);
  }

  static bool hasViewedOnboarding() {
    final box = Hive.box(onboardingBox);
    return box.get(onboardingKey, defaultValue: false);
  }

  // ----------------- Token -----------------

  static Future<void> saveToken(String token) async {
    final box = Hive.box(tokenBox);
    await box.put(tokenKey, token);
  }

  static String? getToken() {
    final box = Hive.box(tokenBox);
    return box.get(tokenKey);
  }

  static Future<void> clearToken() async {
    final box = Hive.box(tokenBox);
    await box.delete(tokenKey);
  }



  // ----------------- Phone Number -----------------

  static Future<void> savePhone(String phone) async {
    final box = Hive.box(phoneBox);
    await box.put(phoneKey, phone);
  }

  static String? getPhone() {
    final box = Hive.box(phoneBox);
    return box.get(phoneKey);
  }

  static Future<void> clearPhone() async {
    final box = Hive.box(phoneBox);
    await box.delete(phoneKey);
  }

  // ----------------- Driver ID -----------------

  static Future<void> saveDriverID(String driverID) async {
    final box = Hive.box(driverIdBox);
    await box.put(idKey, driverID);
  }

  static String? getDriverId() {
    final box = Hive.box(driverIdBox);
    return box.get(idKey);
  }

  static Future<void> clearDriverId() async {
    final box = Hive.box(driverIdBox);
    await box.delete(idKey);
  }

// ----------------- Socket Status -----------------
  static Future<void> saveSocketStatus(bool status) async {
    final box = Hive.box(socketBox);
    await box.put(socketKey, status);
  }

  static bool? getSocketStatus() {
    final box = Hive.box(socketBox);
    return box.get(socketKey);
  }

  static Future<void> clearSocketStatus() async {
    final box = Hive.box(socketBox);
    await box.delete(socketKey);
  }

  // ----------------- Availability -----------------
  static Future<void> setDriverAvailability(bool isAvailable) async {
    final box = Hive.box(availabilityBox);
    await box.put(availabilityKey, isAvailable);
  }

  static bool getDriverAvailability({bool defaultValue = false}) {
    final box = Hive.box(availabilityBox);
    return box.get(availabilityKey, defaultValue: defaultValue);
  }

  static Future<void> clearDriverAvailability() async {
    final box = Hive.box(availabilityBox);
    await box.delete(availabilityKey);
  }

  // ----------------- Profile -----------------

  static Future<void> saveProfileData(LoginData logic) async {
    final box = Hive.box(profileBox);
    final jsonString = jsonEncode(logic.toJson());
    await box.put(profileKey, jsonString);
    _cachedProfileData = logic; // Update cache
  }

  static Future<LoginData?> getProfileData() async {
    final box = Hive.box(profileBox);
    final jsonString = box.get(profileKey);
    if (jsonString != null) {
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return LoginData.fromJson(jsonMap);
    }
    return null;
  }

  static Future<void> clearProfileData() async {
    final box = Hive.box(profileBox);
    await box.delete(profileKey);
  }

  static Future<String?> getProfileId() async {
    final logic = await getProfileData();
    return logic?.id;
  }

  static Future<String?> getFullName() async {
    final logic = await getProfileData();
    return logic?.name;
  }

  /// Get profile data synchronously (cached after first call)
  static LoginData? _cachedProfileData;

  static LoginData? _getCachedProfileData() {
    if (_cachedProfileData != null) {
      return _cachedProfileData;
    }

    try {
      final box = Hive.box(profileBox);
      final jsonString = box.get(profileKey);
      if (jsonString != null && jsonString is String) {
        final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
        _cachedProfileData = LoginData.fromJson(jsonMap);
        return _cachedProfileData;
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  static String? getFullNameSync() {
    return _getCachedProfileData()?.name;
  }

  static Future<String?> getImage() async {
    final logic = await getProfileData();
    return logic?.avatar;
  }

  static String? getImageSync() {
    return _getCachedProfileData()?.avatar;
  }

  /// Clear cached profile data (call when user logs out or updates profile)
  static void clearCachedProfileData() {
    _cachedProfileData = null;
  }

  static Future<String?> getNationalId() async {
    final logic = await getProfileData();
    return logic?.nationalId;
  }

  static Future<String?> getPhoneFromProfile() async {
    final logic = await getProfileData();
    return logic?.phone;
  }

  static Future<String?> getCountry() async {
    final logic = await getProfileData();
    return logic?.country;
  }

  static Future<String?> getState() async {
    final logic = await getProfileData();
    return logic?.state;
  }
  static Future<String?> getCity() async {
    final logic = await getProfileData();
    return logic?.city;
  }


  /// Update only the profile avatar
  static Future<void> updateProfileAvatar(String? avatarPath) async {
    final existingData = await getProfileData();
    if (existingData == null) return;

    final updatedData = LoginData(
      id: existingData.id,
      name: existingData.name,
      phone: existingData.phone,
      nationalId: existingData.nationalId,
      status: existingData.status,
      activationCode: existingData.activationCode,
      active: existingData.active,
      userType: existingData.userType,
      isNotify: existingData.isNotify,
      notifyCount: existingData.notifyCount,
      avatar: avatarPath ?? existingData.avatar,
      passWithoutActivation: existingData.passWithoutActivation,
      language: existingData.language,
      country: existingData.country,
      city: existingData.city,
      token: existingData.token,
      state: existingData.state
    );

    await saveProfileData(updatedData);
  }

  /// Update specific profile fields
  static Future<void> updateProfileFields({
    String? name,
    String? phone,
    String? avatar,
    String? nationalId,
  }) async {
    final existingData = await getProfileData();
    if (existingData == null) return;

    final updatedData = LoginData(
      id: existingData.id,
      name: name ?? existingData.name,
      phone: phone ?? existingData.phone,
      nationalId: nationalId ?? existingData.nationalId,
      status: existingData.status,
      activationCode: existingData.activationCode,
      active: existingData.active,
      userType: existingData.userType,
      isNotify: existingData.isNotify,
      notifyCount: existingData.notifyCount,
      avatar: avatar ?? existingData.avatar,
      passWithoutActivation: existingData.passWithoutActivation,
      language: existingData.language,
      country: existingData.country,
      city: existingData.city,
      state: existingData.state,
      token: existingData.token,
    );

    await saveProfileData(updatedData);
  }

  // ----------------- Language -----------------
  static Future<void> setLanguage(String langCode) async {
    final box = Hive.box(onboardingBox);
    await box.put(languageKey, langCode);
  }

  static String? getLanguage() {
    final box = Hive.box(onboardingBox);
    return box.get(languageKey);
  }

  // ----------------- Generic Data Methods -----------------

  /// Generic method to save any logic to Hive
  static Future<void> setData(String key, dynamic value) async {
    final box =
        Hive.box(onboardingBox); // Using onboardingBox as default storage
    await box.put(key, value);
  }

  /// Generic method to get any logic from Hive
  static dynamic getData(String key) {
    final box =
        Hive.box(onboardingBox); // Using onboardingBox as default storage
    return box.get(key);
  }

  /// Generic method to remove any logic from Hive
  static Future<void> removeData(String key) async {
    final box =
        Hive.box(onboardingBox); // Using onboardingBox as default storage
    await box.delete(key);
  }

  /// Clear all logic from all boxes (useful for logout)
  static Future<void> clearAllData() async {
    await clearToken();
    await clearPhone();
    await removeData('selected_vehicle_type');
    await clearCurrentTrip();
    await clearProfileData();
    await clearDriverId();
    await clearDriverAvailability();
    await clearSocketStatus();
    clearCachedProfileData(); // Clear cached profile data
  }

  // ----------------- Current Trip State (Cache) -----------------

  /// Save current trip data as JSON string
  static Future<void> saveCurrentTrip(Map<String, dynamic> tripData) async {
    final box = Hive.box(tripBox);
    final jsonString = jsonEncode(tripData);
    await box.put(currentTripKey, jsonString);
  }

  /// Get current trip data from cache
  static Map<String, dynamic>? getCurrentTrip() {
    final box = Hive.box(tripBox);
    final jsonString = box.get(currentTripKey);
    if (jsonString != null && jsonString is String) {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    }

    return null;
  }

  /// Save trip sheet state
  static Future<void> saveTripState(String state) async {
    final box = Hive.box(tripBox);
    await box.put(tripStateKey, state);
  }

  /// Get trip sheet state
  static String? getTripState() {
    final box = Hive.box(tripBox);
    return box.get(tripStateKey);
  }

  /// Save hasArrivedAtPickup flag
  static Future<void> saveHasArrivedAtPickup(bool hasArrived) async {
    final box = Hive.box(tripBox);
    await box.put(hasArrivedKey, hasArrived);
  }

  /// Get hasArrivedAtPickup flag
  static bool getHasArrivedAtPickup() {
    final box = Hive.box(tripBox);
    return box.get(hasArrivedKey, defaultValue: false);
  }

  /// Clear all trip data from cache
  static Future<void> clearCurrentTrip() async {
    final box = Hive.box(tripBox);
    await box.delete(currentTripKey);
    await box.delete(tripStateKey);
    await box.delete(hasArrivedKey);
  }
}
