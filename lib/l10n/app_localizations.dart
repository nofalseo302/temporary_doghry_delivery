import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @aboutServices.
  ///
  /// In en, this message translates to:
  /// **'About Swift'**
  String get aboutServices;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @acceptOffers.
  ///
  /// In en, this message translates to:
  /// **'Accept Offers'**
  String get acceptOffers;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'accepted'**
  String get accepted;

  /// No description provided for @accountRecovery.
  ///
  /// In en, this message translates to:
  /// **'Account recovery'**
  String get accountRecovery;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Types'**
  String get accountType;

  /// No description provided for @accountTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the account type to continue.'**
  String get accountTypeSubtitle;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'activate'**
  String get activate;

  /// No description provided for @activationPapers.
  ///
  /// In en, this message translates to:
  /// **'Activation papers'**
  String get activationPapers;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addANameForThePickedLocation.
  ///
  /// In en, this message translates to:
  /// **'Add a name for the picked location'**
  String get addANameForThePickedLocation;

  /// No description provided for @addBanner.
  ///
  /// In en, this message translates to:
  /// **'Add a banner to your account'**
  String get addBanner;

  /// No description provided for @addCardImage.
  ///
  /// In en, this message translates to:
  /// **'Add card image'**
  String get addCardImage;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add your image'**
  String get addImage;

  /// No description provided for @addMoreImages.
  ///
  /// In en, this message translates to:
  /// **'Add More Images'**
  String get addMoreImages;

  /// No description provided for @addPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Add withdrawal Method'**
  String get addPaymentMethod;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo to your account'**
  String get addPhoto;

  /// No description provided for @addRequest.
  ///
  /// In en, this message translates to:
  /// **'Add a new request'**
  String get addRequest;

  /// No description provided for @addVehicleImages.
  ///
  /// In en, this message translates to:
  /// **'Please add vehicle images'**
  String get addVehicleImages;

  /// No description provided for @addmorepicture.
  ///
  /// In en, this message translates to:
  /// **'Add more than one picture of the problem to make it easier to identify and understand the problem'**
  String get addmorepicture;

  /// No description provided for @addphotoandimage.
  ///
  /// In en, this message translates to:
  /// **'Add photos and video'**
  String get addphotoandimage;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get currentBalance;

  /// No description provided for @selectAmountToRecharge.
  ///
  /// In en, this message translates to:
  /// **'Select amount to recharge'**
  String get selectAmountToRecharge;

  /// No description provided for @selectAmountToWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Select amount to withdraw'**
  String get selectAmountToWithdraw;

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get otherAmount;

  /// No description provided for @confirmCharge.
  ///
  /// In en, this message translates to:
  /// **'Confirm charge'**
  String get confirmCharge;

  /// No description provided for @allOffer.
  ///
  /// In en, this message translates to:
  /// **'All offers'**
  String get allOffer;

  /// No description provided for @allOrders.
  ///
  /// In en, this message translates to:
  /// **'All Orders'**
  String get allOrders;

  /// No description provided for @alreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'Already booked'**
  String get alreadyBooked;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'amount'**
  String get amount;

  /// No description provided for @andAcknowledge.
  ///
  /// In en, this message translates to:
  /// **' and acknowledge reading our'**
  String get andAcknowledge;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @applyComplaint.
  ///
  /// In en, this message translates to:
  /// **'Apply Complaint'**
  String get applyComplaint;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval from the app managment team'**
  String get approve;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @areYouSureToLogOut.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to log out?'**
  String get areYouSureToLogOut;

  /// No description provided for @areYouSureWantToDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the account?'**
  String get areYouSureWantToDeleteAccount;

  /// No description provided for @areYouSureWantToLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get areYouSureWantToLogout;

  /// No description provided for @pleaseEnterPasswordToDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Please enter password\n to delete account'**
  String get pleaseEnterPasswordToDeleteAccount;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @askProvider.
  ///
  /// In en, this message translates to:
  /// **'Ask the provider'**
  String get askProvider;

  /// No description provided for @askQuestions.
  ///
  /// In en, this message translates to:
  /// **'We will ask you some questions to collect details about your request and send them to companies and technicians.'**
  String get askQuestions;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get attachFile;

  /// No description provided for @attachFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add more than one picture of the problem to make it easier to identify and understand the problem.'**
  String get attachFileSubtitle;

  /// No description provided for @attachedFiles.
  ///
  /// In en, this message translates to:
  /// **'Attached files'**
  String get attachedFiles;

  /// No description provided for @availableCredit.
  ///
  /// In en, this message translates to:
  /// **'Available Credit'**
  String get availableCredit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'back'**
  String get back;

  /// No description provided for @bothTheStateAndTheGovernorateMustBeChosen.
  ///
  /// In en, this message translates to:
  /// **'Both the country and the governorate must be chosen.'**
  String get bothTheStateAndTheGovernorateMustBeChosen;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @byCreatingAnAccountYouAgree.
  ///
  /// In en, this message translates to:
  /// **'by creating an account, you agree to our User Agreement and acknowledge reading our User Privacy Notice'**
  String get byCreatingAnAccountYouAgree;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @cameraPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera and photo access is required to upload images. Please enable permissions in settings.'**
  String get cameraPermissionMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'cancel'**
  String get cancel;

  /// No description provided for @cancelJourney.
  ///
  /// In en, this message translates to:
  /// **'Cancel Journey'**
  String get cancelJourney;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrder;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'cash'**
  String get cash;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @changeLanguageToContinue.
  ///
  /// In en, this message translates to:
  /// **'Select the language you want to continue using in the app.'**
  String get changeLanguageToContinue;

  /// No description provided for @changeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change Location'**
  String get changeLocation;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change Theme'**
  String get changeTheme;

  /// No description provided for @characters.
  ///
  /// In en, this message translates to:
  /// **'characters'**
  String get characters;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @chatIsView.
  ///
  /// In en, this message translates to:
  /// **'This conversation is for display only.'**
  String get chatIsView;

  /// No description provided for @chooseDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose destination'**
  String get chooseDestination;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguage;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose Location'**
  String get chooseLocation;

  /// No description provided for @choosePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose withdrawal Method'**
  String get choosePaymentMethod;

  /// No description provided for @choosePlaceOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose place on map'**
  String get choosePlaceOnMap;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose the preferred time for implementation'**
  String get chooseTime;

  /// No description provided for @choosetheservice.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of service to be performed'**
  String get choosetheservice;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clickUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Click here to upload image'**
  String get clickUploadImage;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent'**
  String get codeSent;

  /// No description provided for @communicateWithUs.
  ///
  /// In en, this message translates to:
  /// **'contact us'**
  String get communicateWithUs;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'company'**
  String get company;

  /// No description provided for @companyOrTechnician.
  ///
  /// In en, this message translates to:
  /// **'Company or Technician'**
  String get companyOrTechnician;

  /// No description provided for @companyOrTechnicianName.
  ///
  /// In en, this message translates to:
  /// **'Company or Technician Name'**
  String get companyOrTechnicianName;

  /// No description provided for @complaintHasBeenSent.
  ///
  /// In en, this message translates to:
  /// **'Complaint has been sent'**
  String get complaintHasBeenSent;

  /// No description provided for @complaintHasBeenSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Complaint has been sent successfully'**
  String get complaintHasBeenSentSuccessfully;

  /// No description provided for @complaintHasBeenSentSuccessfullyAndWillBeConsideredAsSoonAsPossible.
  ///
  /// In en, this message translates to:
  /// **'Complaint has been sent successfully and will be considered and answerd as soon as possible'**
  String
      get complaintHasBeenSentSuccessfullyAndWillBeConsideredAsSoonAsPossible;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @completedJournies.
  ///
  /// In en, this message translates to:
  /// **'Journies'**
  String get completedJournies;

  /// No description provided for @completedOrders.
  ///
  /// In en, this message translates to:
  /// **'Completed Orders'**
  String get completedOrders;

  /// No description provided for @completedRequests.
  ///
  /// In en, this message translates to:
  /// **'completed requests.'**
  String get completedRequests;

  /// No description provided for @completeYourData.
  ///
  /// In en, this message translates to:
  /// **'Complete your data'**
  String get completeYourData;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'confirm'**
  String get confirm;

  /// No description provided for @confirmAccount.
  ///
  /// In en, this message translates to:
  /// **'Confirm account'**
  String get confirmAccount;

  /// No description provided for @confirmAndSend.
  ///
  /// In en, this message translates to:
  /// **'Confirm and send'**
  String get confirmAndSend;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Yes, confirm location'**
  String get confirmLocation;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get confirmOrder;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmPassword;

  /// No description provided for @confirmPickLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get confirmPickLocation;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionError;

  /// No description provided for @conservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get conservative;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @continu.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continu;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @copyRights.
  ///
  /// In en, this message translates to:
  /// **'@ Alsooq online, all rights reserved 2023 version1.01(build:1011010)'**
  String get copyRights;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'price'**
  String get cost;

  /// No description provided for @coupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get coupon;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Your current location is'**
  String get currentLocation;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @customerReviews.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get customerReviews;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @dataRejected.
  ///
  /// In en, this message translates to:
  /// **'Data Rejected for the following reason'**
  String get dataRejected;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @defaultbtn.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultbtn;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deniedOrder.
  ///
  /// In en, this message translates to:
  /// **'Reject Order'**
  String get deniedOrder;

  /// No description provided for @descripe.
  ///
  /// In en, this message translates to:
  /// **'Describe your problem and need clearly'**
  String get descripe;

  /// No description provided for @digits.
  ///
  /// In en, this message translates to:
  /// **'digits'**
  String get digits;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @stopAt.
  ///
  /// In en, this message translates to:
  /// **'Stop at'**
  String get stopAt;

  /// No description provided for @distanceTravelled.
  ///
  /// In en, this message translates to:
  /// **'Distance traveled'**
  String get distanceTravelled;

  /// No description provided for @documentExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Document expiry date'**
  String get documentExpiryDate;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'already have an account ?'**
  String get dontHaveAccount;

  /// No description provided for @doWantToEnd.
  ///
  /// In en, this message translates to:
  /// **'Do you want to end this order?'**
  String get doWantToEnd;

  /// No description provided for @doYouHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Do you have an account ?'**
  String get doYouHaveAnAccount;

  /// No description provided for @doYouWannaCancelTheJourney.
  ///
  /// In en, this message translates to:
  /// **'Do you want to cancel the journey?'**
  String get doYouWannaCancelTheJourney;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @driverLicense.
  ///
  /// In en, this message translates to:
  /// **'Driver’s License'**
  String get driverLicense;

  /// No description provided for @driverLicenseInfo.
  ///
  /// In en, this message translates to:
  /// **'Driver’s License Information'**
  String get driverLicenseInfo;

  /// No description provided for @driverLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s license number'**
  String get driverLicenseNumber;

  /// No description provided for @dropHereToAttachOr.
  ///
  /// In en, this message translates to:
  /// **'Drop here to attach or'**
  String get dropHereToAttachOr;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Preferred time for implementation'**
  String get duration;

  /// No description provided for @duringWeek.
  ///
  /// In en, this message translates to:
  /// **'During the week'**
  String get duringWeek;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editData.
  ///
  /// In en, this message translates to:
  /// **'Edit data'**
  String get editData;

  /// No description provided for @editYourInformation.
  ///
  /// In en, this message translates to:
  /// **'Edit your information'**
  String get editYourInformation;

  /// No description provided for @egypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get egypt;

  /// No description provided for @egp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get egp;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailMustBeEntered.
  ///
  /// In en, this message translates to:
  /// **'Email Must Be Entered'**
  String get emailMustBeEntered;

  /// No description provided for @emptyCity.
  ///
  /// In en, this message translates to:
  /// **'Please select city'**
  String get emptyCity;

  /// No description provided for @emptyCountry.
  ///
  /// In en, this message translates to:
  /// **'Please select country'**
  String get emptyCountry;

  /// No description provided for @enableLocationFromSettingsdel.
  ///
  /// In en, this message translates to:
  /// **'Enable Location From Settings'**
  String get enableLocationFromSettingsdel;

  /// No description provided for @enter6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Enter 6 digit code'**
  String get enter6DigitCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter Name'**
  String get enterName;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPassword;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get enterCurrentPassword;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number so we can send the code.'**
  String get enterPhoneNumber;

  /// No description provided for @enterStrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a strong password that contains at least 8 characters including letters and numbers.'**
  String get enterStrongPassword;

  /// No description provided for @enterTheCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the free code to continue'**
  String get enterTheCode;

  /// No description provided for @enterTheCodeThatWasSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the code that was sent to'**
  String get enterTheCodeThatWasSentTo;

  /// No description provided for @enterTheNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter the number you transferred from'**
  String get enterTheNumber;

  /// No description provided for @enterThePasswordToDelete.
  ///
  /// In en, this message translates to:
  /// **'Enter the password to delete the account'**
  String get enterThePasswordToDelete;

  /// No description provided for @enterVehicleColor.
  ///
  /// In en, this message translates to:
  /// **'Please enter vehicle color'**
  String get enterVehicleColor;

  /// No description provided for @enterVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter your vehicle details'**
  String get enterVehicleDetails;

  /// No description provided for @enterValidPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid plate number'**
  String get enterValidPlateNumber;

  /// No description provided for @licensePlateNumber.
  ///
  /// In en, this message translates to:
  /// **'license’s plate number'**
  String get licensePlateNumber;

  /// No description provided for @enterLicensePlateNumber.
  ///
  /// In en, this message translates to:
  /// **'enter your license’s plate number'**
  String get enterLicensePlateNumber;

  /// No description provided for @enter_valid_otp.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid OTP'**
  String get enter_valid_otp;

  /// No description provided for @enter_vehicle_color.
  ///
  /// In en, this message translates to:
  /// **'Enter vehicle color'**
  String get enter_vehicle_color;

  /// No description provided for @entertheoffercode.
  ///
  /// In en, this message translates to:
  /// **'Enter the offer code if you have it'**
  String get entertheoffercode;

  /// No description provided for @enterthedatatoactivationofyouraccount.
  ///
  /// In en, this message translates to:
  /// **'Enter the data to activation of your account'**
  String get enterthedatatoactivationofyouraccount;

  /// No description provided for @examinationPapers.
  ///
  /// In en, this message translates to:
  /// **'Your papers'**
  String get examinationPapers;

  /// No description provided for @expDriverLicense.
  ///
  /// In en, this message translates to:
  /// **'Expiration date of the driver\'s license'**
  String get expDriverLicense;

  /// No description provided for @expVehicleLicense.
  ///
  /// In en, this message translates to:
  /// **'Vehicle license expiration date'**
  String get expVehicleLicense;

  /// No description provided for @expectedDuraction.
  ///
  /// In en, this message translates to:
  /// **'Expected time'**
  String get expectedDuraction;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @expiredOrder.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredOrder;

  /// No description provided for @failTolLoadData.
  ///
  /// In en, this message translates to:
  /// **'Fail to load data'**
  String get failTolLoadData;

  /// No description provided for @failTolUpLoadData.
  ///
  /// In en, this message translates to:
  /// **'Fail to upload data'**
  String get failTolUpLoadData;

  /// No description provided for @failedToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image'**
  String get failedToPickImage;

  /// No description provided for @failed_to_send_otp.
  ///
  /// In en, this message translates to:
  /// **'Failed to send OTP. Please try again.'**
  String get failed_to_send_otp;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @fileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get fileNotFound;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File too large. Maximum size is'**
  String get fileTooLarge;

  /// No description provided for @fileTooLargeMessage.
  ///
  /// In en, this message translates to:
  /// **'File too large. Maximum size is'**
  String get fileTooLargeMessage;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Fill all fields'**
  String get fillAllFields;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us on'**
  String get followUs;

  /// No description provided for @forgetPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number so we can send the code.'**
  String get forgetPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @fromSmartOnline.
  ///
  /// In en, this message translates to:
  /// **'From\nSmart Online Solutiions'**
  String get fromSmartOnline;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'governorate'**
  String get governorate;

  /// No description provided for @grossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross Profit'**
  String get grossProfit;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Do you have an account ?'**
  String get haveAccount;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @hm.
  ///
  /// In en, this message translates to:
  /// **'H:M'**
  String get hm;

  /// No description provided for @idCardNumber.
  ///
  /// In en, this message translates to:
  /// **'ID card number'**
  String get idCardNumber;

  /// No description provided for @idCardNumberValidation.
  ///
  /// In en, this message translates to:
  /// **'ID card number must be 14 digits'**
  String get idCardNumberValidation;

  /// No description provided for @idImageBack.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s license ( back )'**
  String get idImageBack;

  /// No description provided for @idImageFront.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s license ( Front )'**
  String get idImageFront;

  /// No description provided for @illustration.
  ///
  /// In en, this message translates to:
  /// **'Illustrative image'**
  String get illustration;

  /// No description provided for @imHere.
  ///
  /// In en, this message translates to:
  /// **'I\'m here'**
  String get imHere;

  /// No description provided for @immediately.
  ///
  /// In en, this message translates to:
  /// **'immediately'**
  String get immediately;

  /// No description provided for @infoSend.
  ///
  /// In en, this message translates to:
  /// **'Info send successfully'**
  String get infoSend;

  /// No description provided for @inspectionPapers.
  ///
  /// In en, this message translates to:
  /// **'Inspection papers'**
  String get inspectionPapers;

  /// No description provided for @inspectionPapers2.
  ///
  /// In en, this message translates to:
  /// **'(the papers received from the center)'**
  String get inspectionPapers2;

  /// No description provided for @inspectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Inspection Status'**
  String get inspectionStatus;

  /// No description provided for @instaPay.
  ///
  /// In en, this message translates to:
  /// **'InstaPay'**
  String get instaPay;

  /// No description provided for @invalidFileType.
  ///
  /// In en, this message translates to:
  /// **'Invalid file type. Supported formats:'**
  String get invalidFileType;

  /// No description provided for @invalidFileTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Invalid file type. Supported formats:'**
  String get invalidFileTypeMessage;

  /// No description provided for @invalidUser.
  ///
  /// In en, this message translates to:
  /// **'Invalid User'**
  String get invalidUser;

  /// No description provided for @itSeamsLikeYouHaveNotPickedALocation.
  ///
  /// In en, this message translates to:
  /// **'it seams like you have not picked a location'**
  String get itSeamsLikeYouHaveNotPickedALocation;

  /// No description provided for @journeyCompletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'The journey was completed successfully! The amount due from the client is'**
  String get journeyCompletedSuccessfully;

  /// No description provided for @journeyDate.
  ///
  /// In en, this message translates to:
  /// **'Journey Date'**
  String get journeyDate;

  /// No description provided for @journeyDuration.
  ///
  /// In en, this message translates to:
  /// **'journey duration'**
  String get journeyDuration;

  /// No description provided for @kilometer.
  ///
  /// In en, this message translates to:
  /// **'KM'**
  String get kilometer;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language you want to continue in the application in'**
  String get languageSubtitle;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @latestTransactions.
  ///
  /// In en, this message translates to:
  /// **'Latest Transactions'**
  String get latestTransactions;

  /// No description provided for @latestTrips.
  ///
  /// In en, this message translates to:
  /// **'Lastest Trips'**
  String get latestTrips;

  /// No description provided for @letsDoItAgain.
  ///
  /// In en, this message translates to:
  /// **'let\'s do it again'**
  String get letsDoItAgain;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License or commercial register'**
  String get license;

  /// No description provided for @licenseExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'License Expiry Date'**
  String get licenseExpiryDate;

  /// No description provided for @licenseImage.
  ///
  /// In en, this message translates to:
  /// **'add license image'**
  String get licenseImage;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @logInFailed.
  ///
  /// In en, this message translates to:
  /// **'login Failed'**
  String get logInFailed;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginToStartTourTrip.
  ///
  /// In en, this message translates to:
  /// **'Login to start your trip'**
  String get loginToStartTourTrip;

  /// No description provided for @enter_valid_email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enter_valid_email;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @main.
  ///
  /// In en, this message translates to:
  /// **'main'**
  String get main;

  /// No description provided for @makeOffer.
  ///
  /// In en, this message translates to:
  /// **'Make Offer'**
  String get makeOffer;

  /// No description provided for @mandatory.
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get mandatory;

  /// No description provided for @maxSize.
  ///
  /// In en, this message translates to:
  /// **'Max Size'**
  String get maxSize;

  /// No description provided for @maximumAmountOfImages.
  ///
  /// In en, this message translates to:
  /// **'Maximum Amount of Images 5'**
  String get maximumAmountOfImages;

  /// No description provided for @maximumImagesAllowed.
  ///
  /// In en, this message translates to:
  /// **'Maximum images allowed'**
  String get maximumImagesAllowed;

  /// No description provided for @maximumImagesReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum images reached'**
  String get maximumImagesReached;

  /// No description provided for @maximumSize.
  ///
  /// In en, this message translates to:
  /// **'Maximum size'**
  String get maximumSize;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message...'**
  String get message;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get minute;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'model'**
  String get model;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get months;

  /// No description provided for @moreAllowed.
  ///
  /// In en, this message translates to:
  /// **'more allowed'**
  String get moreAllowed;

  /// No description provided for @must_select_images.
  ///
  /// In en, this message translates to:
  /// **'You must select images'**
  String get must_select_images;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccount;

  /// No description provided for @myEarnings.
  ///
  /// In en, this message translates to:
  /// **'My Earnings'**
  String get myEarnings;

  /// No description provided for @myOfferDetails.
  ///
  /// In en, this message translates to:
  /// **'My Offer Details'**
  String get myOfferDetails;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @myTrips.
  ///
  /// In en, this message translates to:
  /// **'My Trips'**
  String get myTrips;

  /// No description provided for @myoffers.
  ///
  /// In en, this message translates to:
  /// **'My offers'**
  String get myoffers;

  /// No description provided for @nameMustBeEntered.
  ///
  /// In en, this message translates to:
  /// **'Name Must be enterd'**
  String get nameMustBeEntered;

  /// No description provided for @needHelp.
  ///
  /// In en, this message translates to:
  /// **'Need Help'**
  String get needHelp;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get netProfit;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @noChats.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChats;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'no data found'**
  String get noDataFound;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @noTransactionYet.
  ///
  /// In en, this message translates to:
  /// **'No transaction yet'**
  String get noTransactionYet;

  /// No description provided for @notApproved.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get notApproved;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @numberOfRatings.
  ///
  /// In en, this message translates to:
  /// **'Number of ratings'**
  String get numberOfRatings;

  /// No description provided for @numberOfTrips.
  ///
  /// In en, this message translates to:
  /// **'Number of trips'**
  String get numberOfTrips;

  /// No description provided for @numberOfUnit.
  ///
  /// In en, this message translates to:
  /// **'Number Of Unit'**
  String get numberOfUnit;

  /// No description provided for @offer.
  ///
  /// In en, this message translates to:
  /// **'offer'**
  String get offer;

  /// No description provided for @offerCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the offer code'**
  String get offerCode;

  /// No description provided for @offerDetails.
  ///
  /// In en, this message translates to:
  /// **'Offer Details'**
  String get offerDetails;

  /// No description provided for @offerDone.
  ///
  /// In en, this message translates to:
  /// **'Offer done'**
  String get offerDone;

  /// No description provided for @offerPrice.
  ///
  /// In en, this message translates to:
  /// **'Offer Price'**
  String get offerPrice;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'offers'**
  String get offers;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get ok;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Your journey to earnings starts here'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Doghry! With Doghry, you can start your journey to earn extra income in a simple and flexible way.'**
  String get onboardingSubtitle1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'All your tools for success in one place'**
  String get onboardingTitle2;

  /// No description provided for @onboardingSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'With us, you can manage all the details of your work from one place—from tracking trips to increasing your income. All you have to do is start... and we\'ll help you with the rest.'**
  String get onboardingSubtitle2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'You are the captain... and you are the decision maker'**
  String get onboardingTitle3;

  /// No description provided for @onboardingSubtitle3.
  ///
  /// In en, this message translates to:
  /// **'With us, choose your working hours and start increasing your income in the way that suits you... everything is under your control!'**
  String get onboardingSubtitle3;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @welcomeSupTitle1.
  ///
  /// In en, this message translates to:
  /// **'Start your journey and earn with\n'**
  String get welcomeSupTitle1;

  /// No description provided for @welcomeSupTitle2.
  ///
  /// In en, this message translates to:
  /// **' - drive smart, drive free.'**
  String get welcomeSupTitle2;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back !'**
  String get welcomeBack;

  /// No description provided for @loginSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Doghry , login now'**
  String get loginSubTitle;

  /// No description provided for @passwordRecovery.
  ///
  /// In en, this message translates to:
  /// **'Password Recovery'**
  String get passwordRecovery;

  /// No description provided for @doghry.
  ///
  /// In en, this message translates to:
  /// **'Doghry'**
  String get doghry;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @onlineFor.
  ///
  /// In en, this message translates to:
  /// **'Online for'**
  String get onlineFor;

  /// No description provided for @onlineFreeClassifieds.
  ///
  /// In en, this message translates to:
  /// **'Online Free Classifieds'**
  String get onlineFreeClassifieds;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @orderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The order has been confirmed.'**
  String get orderConfirmed;

  /// No description provided for @orderDescription.
  ///
  /// In en, this message translates to:
  /// **'Order Description'**
  String get orderDescription;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumber;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @orLoginWith.
  ///
  /// In en, this message translates to:
  /// **'Or login with'**
  String get orLoginWith;

  /// No description provided for @orSignUpWith.
  ///
  /// In en, this message translates to:
  /// **'Or sign up with'**
  String get orSignUpWith;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get other;

  /// No description provided for @otp_expired.
  ///
  /// In en, this message translates to:
  /// **'The OTP has expired. Please request a new one.'**
  String get otp_expired;

  /// No description provided for @otp_sent_successfully.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully'**
  String get otp_sent_successfully;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordDoesNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Password does not match'**
  String get passwordDoesNotMatch;

  /// No description provided for @passwordLowercaseError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one lowercase letter'**
  String get passwordLowercaseError;

  /// No description provided for @passwordMustBeAtEightCharacters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least nine characters long'**
  String get passwordMustBeAtEightCharacters;

  /// No description provided for @passwordMustBeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Password must be confirmed'**
  String get passwordMustBeConfirmed;

  /// No description provided for @passwordMustBeEntered.
  ///
  /// In en, this message translates to:
  /// **'Password must be entered'**
  String get passwordMustBeEntered;

  /// No description provided for @passwordNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Password does not match'**
  String get passwordNotMatch;

  /// No description provided for @passwordNumberError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get passwordNumberError;

  /// No description provided for @passwordSpecialCharError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one special character'**
  String get passwordSpecialCharError;

  /// No description provided for @passwordUppercaseError.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get passwordUppercaseError;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @payBy.
  ///
  /// In en, this message translates to:
  /// **'Pay By'**
  String get payBy;

  /// No description provided for @payementMeathod.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payementMeathod;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the appropriate payment method'**
  String get paymentTitle;

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentType;

  /// No description provided for @permissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera and photo access is required to upload images. Please enable permissions in settings.'**
  String get permissionDeniedMessage;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequired;

  /// No description provided for @personalData.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalData;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phoneNumberMustBeEntered.
  ///
  /// In en, this message translates to:
  /// **'Phone Number Must Be Entered'**
  String get phoneNumberMustBeEntered;

  /// No description provided for @pickImageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add more than one picture of the problem to make it easier to identify and understand the problem.'**
  String get pickImageSubtitle;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @platformValue.
  ///
  /// In en, this message translates to:
  /// **'platformValue'**
  String get platformValue;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'please confirm password'**
  String get pleaseConfirmPassword;

  /// No description provided for @pleaseEnableLocationService.
  ///
  /// In en, this message translates to:
  /// **'please enable location service'**
  String get pleaseEnableLocationService;

  /// No description provided for @pleaseEnterTheAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter the amount'**
  String get pleaseEnterTheAmount;

  /// No description provided for @pleaseNotValidEmpty.
  ///
  /// In en, this message translates to:
  /// **'password not valid empty'**
  String get pleaseNotValidEmpty;

  /// No description provided for @pleaseSelectAnImage.
  ///
  /// In en, this message translates to:
  /// **'Please select an image'**
  String get pleaseSelectAnImage;

  /// No description provided for @pleaseSelectImage.
  ///
  /// In en, this message translates to:
  /// **'please select image'**
  String get pleaseSelectImage;

  /// No description provided for @pleaseSelectVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Please select vehicle type'**
  String get pleaseSelectVehicleType;

  /// No description provided for @please_enter_back_image.
  ///
  /// In en, this message translates to:
  /// **'Please enter back image'**
  String get please_enter_back_image;

  /// No description provided for @please_enter_expiry_date.
  ///
  /// In en, this message translates to:
  /// **'Please enter expiry date'**
  String get please_enter_expiry_date;

  /// No description provided for @please_enter_front_image.
  ///
  /// In en, this message translates to:
  /// **'Please enter front image'**
  String get please_enter_front_image;

  /// No description provided for @please_enter_phone_number.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number to continue '**
  String get please_enter_phone_number;

  /// No description provided for @please_select_a_city.
  ///
  /// In en, this message translates to:
  /// **'Please select a city'**
  String get please_select_a_city;

  /// No description provided for @please_select_profile_image.
  ///
  /// In en, this message translates to:
  /// **'Please select a profile image'**
  String get please_select_profile_image;

  /// No description provided for @pound.
  ///
  /// In en, this message translates to:
  /// **'E.G'**
  String get pound;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @previousLocation.
  ///
  /// In en, this message translates to:
  /// **'Previous locations'**
  String get previousLocation;

  /// No description provided for @previousWork.
  ///
  /// In en, this message translates to:
  /// **'Previous work'**
  String get previousWork;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @totalFare.
  ///
  /// In en, this message translates to:
  /// **'Total fare'**
  String get totalFare;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @problem.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get problem;

  /// No description provided for @problemDescription.
  ///
  /// In en, this message translates to:
  /// **'Problem description'**
  String get problemDescription;

  /// No description provided for @problemType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get problemType;

  /// No description provided for @processFailed.
  ///
  /// In en, this message translates to:
  /// **'Proccess has been Failed'**
  String get processFailed;

  /// No description provided for @providedServices.
  ///
  /// In en, this message translates to:
  /// **'Provided services'**
  String get providedServices;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'rate'**
  String get rate;

  /// No description provided for @rateHasBeenSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Rate has been submitted successfully'**
  String get rateHasBeenSubmittedSuccessfully;

  /// No description provided for @rateSuccessfullySent.
  ///
  /// In en, this message translates to:
  /// **'Rate Successfully Sent'**
  String get rateSuccessfullySent;

  /// No description provided for @rateTheJourney.
  ///
  /// In en, this message translates to:
  /// **'Rate the journey'**
  String get rateTheJourney;

  /// No description provided for @readLess.
  ///
  /// In en, this message translates to:
  /// **'Read less'**
  String get readLess;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @recharageWallet.
  ///
  /// In en, this message translates to:
  /// **'Recharage Wallet'**
  String get recharageWallet;

  /// No description provided for @rechargeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Wallet recharged successfully'**
  String get rechargeSuccess;

  /// No description provided for @rechargeFailed.
  ///
  /// In en, this message translates to:
  /// **'Recharge failed. Please try again'**
  String get rechargeFailed;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment was cancelled'**
  String get paymentCancelled;

  /// No description provided for @recived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get recived;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @registerAsUser.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get registerAsUser;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'welcome to Doghry Create an account now'**
  String get registerSubtitle;

  /// No description provided for @reOrder.
  ///
  /// In en, this message translates to:
  /// **'Re-order'**
  String get reOrder;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @finishedOrders.
  ///
  /// In en, this message translates to:
  /// **'Finished Orders'**
  String get finishedOrders;

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get Help'**
  String get getHelp;

  /// No description provided for @delivery_time.
  ///
  /// In en, this message translates to:
  /// **'Delivery Time'**
  String get delivery_time;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @delivery_fees.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fees'**
  String get delivery_fees;

  /// No description provided for @service_fees.
  ///
  /// In en, this message translates to:
  /// **'Service Fees'**
  String get service_fees;

  /// No description provided for @total_order_value.
  ///
  /// In en, this message translates to:
  /// **'Total Order Value'**
  String get total_order_value;

  /// No description provided for @payment_method.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get payment_method;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get paymentDetails;

  /// No description provided for @reorderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter the time you need to re-request the service.'**
  String get reorderSubtitle;

  /// No description provided for @reorderTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-order Service'**
  String get reorderTitle;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'request'**
  String get request;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'requests'**
  String get requests;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'required field'**
  String get requiredField;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @reuploadData.
  ///
  /// In en, this message translates to:
  /// **'Please re-upload the data again'**
  String get reuploadData;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'review'**
  String get review;

  /// No description provided for @reviewState.
  ///
  /// In en, this message translates to:
  /// **'review state'**
  String get reviewState;

  /// No description provided for @safetyValues.
  ///
  /// In en, this message translates to:
  /// **'Rate us'**
  String get safetyValues;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveUpdate.
  ///
  /// In en, this message translates to:
  /// **'Save update'**
  String get saveUpdate;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search....'**
  String get search;

  /// No description provided for @searchForTrip.
  ///
  /// In en, this message translates to:
  /// **'Search for a trip'**
  String get searchForTrip;

  /// No description provided for @selectImageSource.
  ///
  /// In en, this message translates to:
  /// **'Select Image Source'**
  String get selectImageSource;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get selectLocation;

  /// No description provided for @selectTheServicesYouProvide.
  ///
  /// In en, this message translates to:
  /// **'Select the services you provide'**
  String get selectTheServicesYouProvide;

  /// No description provided for @selectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select unit type'**
  String get selectUnit;

  /// No description provided for @selectVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle Type'**
  String get selectVehicleType;

  /// No description provided for @selectVehicleYear.
  ///
  /// In en, this message translates to:
  /// **'Please select vehicle year'**
  String get selectVehicleYear;

  /// No description provided for @selectValue.
  ///
  /// In en, this message translates to:
  /// **'Select Value'**
  String get selectValue;

  /// No description provided for @selectBrand.
  ///
  /// In en, this message translates to:
  /// **'Select Brand'**
  String get selectBrand;

  /// No description provided for @selectModel.
  ///
  /// In en, this message translates to:
  /// **'Select Model'**
  String get selectModel;

  /// No description provided for @selectedImages.
  ///
  /// In en, this message translates to:
  /// **'Selected Images'**
  String get selectedImages;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @sendRequestCost.
  ///
  /// In en, this message translates to:
  /// **'Send the requested cost mentioned to the number below, then upload a photo confirming the transfer process.'**
  String get sendRequestCost;

  /// No description provided for @serviceProviderInformation.
  ///
  /// In en, this message translates to:
  /// **'Register a service provider'**
  String get serviceProviderInformation;

  /// No description provided for @serviceProviderRegistration.
  ///
  /// In en, this message translates to:
  /// **'Service Provider Registration'**
  String get serviceProviderRegistration;

  /// No description provided for @serviceProviderType.
  ///
  /// In en, this message translates to:
  /// **'Service Provider Type'**
  String get serviceProviderType;

  /// No description provided for @serviceType.
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get serviceType;

  /// No description provided for @setdefault.
  ///
  /// In en, this message translates to:
  /// **'Set Default'**
  String get setdefault;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @showDetails.
  ///
  /// In en, this message translates to:
  /// **'Show Details'**
  String get showDetails;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @showMyOfferDetails.
  ///
  /// In en, this message translates to:
  /// **'Show my offer details'**
  String get showMyOfferDetails;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @slideToCompleteJourney.
  ///
  /// In en, this message translates to:
  /// **'slide to complete the journey'**
  String get slideToCompleteJourney;

  /// No description provided for @smartOnlineSolutions.
  ///
  /// In en, this message translates to:
  /// **'Smart Online Solutiions'**
  String get smartOnlineSolutions;

  /// No description provided for @someThingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get someThingWentWrong;

  /// No description provided for @splashSubTitle1.
  ///
  /// In en, this message translates to:
  /// **'With driver, book your ride easily, track your driver in real time, and pay securely. Enjoy a convenient and reliable transportation experience. Download the app now!'**
  String get splashSubTitle1;

  /// No description provided for @splashSubTitle2.
  ///
  /// In en, this message translates to:
  /// **'Track your driver in real time via map from the moment you accept the trip until he arrives at your location.'**
  String get splashSubTitle2;

  /// No description provided for @splashSubTitle3.
  ///
  /// In en, this message translates to:
  /// **'With driver, enjoy the flexibility of paying through multiple options, whether it is cash, card or driver wallet. Choose the method that suits you and pay safely.'**
  String get splashSubTitle3;

  /// No description provided for @splashTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to driver'**
  String get splashTitle1;

  /// No description provided for @splashTitle2.
  ///
  /// In en, this message translates to:
  /// **'Real-time driver tracking'**
  String get splashTitle2;

  /// No description provided for @splashTitle3.
  ///
  /// In en, this message translates to:
  /// **'Multiple payment options'**
  String get splashTitle3;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @startYourTrip.
  ///
  /// In en, this message translates to:
  /// **'Start your trip now'**
  String get startYourTrip;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'state'**
  String get state;

  /// No description provided for @step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get step;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get off;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitAComplaint.
  ///
  /// In en, this message translates to:
  /// **'Submit a Complaint'**
  String get submitAComplaint;

  /// No description provided for @successSendDate.
  ///
  /// In en, this message translates to:
  /// **'Date sent successfully'**
  String get successSendDate;

  /// No description provided for @successfully.
  ///
  /// In en, this message translates to:
  /// **'Successfully completed'**
  String get successfully;

  /// No description provided for @supplierData.
  ///
  /// In en, this message translates to:
  /// **'Supplier Data'**
  String get supplierData;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportedFormats.
  ///
  /// In en, this message translates to:
  /// **'Supported Formats'**
  String get supportedFormats;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'System Mode'**
  String get systemMode;

  /// No description provided for @taf3eel.
  ///
  /// In en, this message translates to:
  /// **'confirm'**
  String get taf3eel;

  /// No description provided for @tapHereToAttachOr.
  ///
  /// In en, this message translates to:
  /// **'tap here to attach or'**
  String get tapHereToAttachOr;

  /// No description provided for @tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to Upload'**
  String get tapToUpload;

  /// No description provided for @technical.
  ///
  /// In en, this message translates to:
  /// **'technical'**
  String get technical;

  /// No description provided for @termsAConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAConditions;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms And Conditions'**
  String get termsAndConditions;

  /// No description provided for @theDataHasBeenSent.
  ///
  /// In en, this message translates to:
  /// **'The data has been sent successfully and will be reviewed as soon as possible'**
  String get theDataHasBeenSent;

  /// No description provided for @thereAreNoGovernorates.
  ///
  /// In en, this message translates to:
  /// **'There are no Governorates for this country'**
  String get thereAreNoGovernorates;

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get thisFieldIsRequired;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get time;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @toConfirmYourAccount.
  ///
  /// In en, this message translates to:
  /// **'To confirm your account'**
  String get toConfirmYourAccount;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @todayEarnings.
  ///
  /// In en, this message translates to:
  /// **'Today Earnings'**
  String get todayEarnings;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @transferAccount.
  ///
  /// In en, this message translates to:
  /// **'Transfer Account'**
  String get transferAccount;

  /// No description provided for @transferAccountSendFrom.
  ///
  /// In en, this message translates to:
  /// **'Enter the account you transferred to'**
  String get transferAccountSendFrom;

  /// No description provided for @transferNumber.
  ///
  /// In en, this message translates to:
  /// **'Transfer number'**
  String get transferNumber;

  /// No description provided for @tripNumber.
  ///
  /// In en, this message translates to:
  /// **'Trip number'**
  String get tripNumber;

  /// No description provided for @tripStarted.
  ///
  /// In en, this message translates to:
  /// **'You can now start your first trip with us, enjoy'**
  String get tripStarted;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @performanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your progress and earn more money by keeping great performance !'**
  String get performanceTitle;

  /// No description provided for @acceptanceRate.
  ///
  /// In en, this message translates to:
  /// **'Acceptance\n Rate'**
  String get acceptanceRate;

  /// No description provided for @cancellationRate.
  ///
  /// In en, this message translates to:
  /// **'Cancellation\n Rate'**
  String get cancellationRate;

  /// No description provided for @overallRating.
  ///
  /// In en, this message translates to:
  /// **'Overall\n Rating'**
  String get overallRating;

  /// No description provided for @completedTrips.
  ///
  /// In en, this message translates to:
  /// **'Completed\n Trips '**
  String get completedTrips;

  /// No description provided for @weeklyBonus.
  ///
  /// In en, this message translates to:
  /// **'Weekly\n Bonus '**
  String get weeklyBonus;

  /// No description provided for @earnBonusMessage.
  ///
  /// In en, this message translates to:
  /// **'Earn an extra {amount} when you complete {trips} trips this week'**
  String earnBonusMessage(String amount, int trips);

  /// No description provided for @vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicles;

  /// No description provided for @yourVehicles.
  ///
  /// In en, this message translates to:
  /// **'Your Vehicles'**
  String get yourVehicles;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add Vehicle'**
  String get addVehicle;

  /// No description provided for @lowBattery.
  ///
  /// In en, this message translates to:
  /// **'Low Battery'**
  String get lowBattery;

  /// No description provided for @chargeYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Please Charge Your Device'**
  String get chargeYourPhone;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @performanceWarning.
  ///
  /// In en, this message translates to:
  /// **'Your cancellation rate is slightly high\n try to accept more more requests '**
  String get performanceWarning;

  /// No description provided for @filterBy.
  ///
  /// In en, this message translates to:
  /// **'Filter by'**
  String get filterBy;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get years;

  /// No description provided for @selectTimePeriod.
  ///
  /// In en, this message translates to:
  /// **'Select time period'**
  String get selectTimePeriod;

  /// No description provided for @tryAnotherWay.
  ///
  /// In en, this message translates to:
  /// **'Try another way'**
  String get tryAnotherWay;

  /// No description provided for @typeAd.
  ///
  /// In en, this message translates to:
  /// **'Type Ad'**
  String get typeAd;

  /// No description provided for @typeEmail.
  ///
  /// In en, this message translates to:
  /// **'Type email'**
  String get typeEmail;

  /// No description provided for @typeInYourCode.
  ///
  /// In en, this message translates to:
  /// **'Type in your code'**
  String get typeInYourCode;

  /// No description provided for @typeName.
  ///
  /// In en, this message translates to:
  /// **'Type name'**
  String get typeName;

  /// No description provided for @typePassword.
  ///
  /// In en, this message translates to:
  /// **'Type Password'**
  String get typePassword;

  /// No description provided for @typePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Type Phone number'**
  String get typePhoneNumber;

  /// No description provided for @unitType.
  ///
  /// In en, this message translates to:
  /// **'Unit Type'**
  String get unitType;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'upload'**
  String get upload;

  /// No description provided for @uploadNewImages.
  ///
  /// In en, this message translates to:
  /// **'You didn\'t upload new images yet'**
  String get uploadNewImages;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @uponConfirmationTheAddedDataWillBeReviewed.
  ///
  /// In en, this message translates to:
  /// **'Upon confirmation, the added data will be reviewed'**
  String get uponConfirmationTheAddedDataWillBeReviewed;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @userAgreementNotice.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to our User Agreement and acknowledge reading our User Privacy Notice'**
  String get userAgreementNotice;

  /// No description provided for @userPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'User Privacy Notice'**
  String get userPrivacyNotice;

  /// No description provided for @vechicleLicense.
  ///
  /// In en, this message translates to:
  /// **'Vehicle license'**
  String get vechicleLicense;

  /// No description provided for @vechicleImage.
  ///
  /// In en, this message translates to:
  /// **'Vehicle images (up to 5 images maximum)'**
  String get vechicleImage;

  /// No description provided for @vechicleImage2.
  ///
  /// In en, this message translates to:
  /// **'Vehicle images'**
  String get vechicleImage2;

  /// No description provided for @vechicleImageBack.
  ///
  /// In en, this message translates to:
  /// **'Back image of the vehicle license'**
  String get vechicleImageBack;

  /// No description provided for @vechicleImageFront.
  ///
  /// In en, this message translates to:
  /// **'Front image of the vehicle license'**
  String get vechicleImageFront;

  /// No description provided for @vechicleImagemax.
  ///
  /// In en, this message translates to:
  /// **'(up to 5 images maximum)'**
  String get vechicleImagemax;

  /// No description provided for @vechicleImages.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Images'**
  String get vechicleImages;

  /// No description provided for @vechicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number'**
  String get vechicleNumber;

  /// No description provided for @vehicleColor.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Color'**
  String get vehicleColor;

  /// No description provided for @vehicleData.
  ///
  /// In en, this message translates to:
  /// **'Vehicle data'**
  String get vehicleData;

  /// No description provided for @vehicleDocument.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Document'**
  String get vehicleDocument;

  /// No description provided for @vehicleInfo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Info'**
  String get vehicleInfo;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Model'**
  String get vehicleModel;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Type'**
  String get vehicleType;

  /// No description provided for @verifedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Verifed successfully'**
  String get verifedSuccessfully;

  /// No description provided for @verificationCodeIsWrong.
  ///
  /// In en, this message translates to:
  /// **'Verification Code Is Wrong'**
  String get verificationCodeIsWrong;

  /// No description provided for @viewAllOffer.
  ///
  /// In en, this message translates to:
  /// **'View all offers'**
  String get viewAllOffer;

  /// No description provided for @viewOffer.
  ///
  /// In en, this message translates to:
  /// **'View offer'**
  String get viewOffer;

  /// No description provided for @visitCode.
  ///
  /// In en, this message translates to:
  /// **'Visit Cost'**
  String get visitCode;

  /// No description provided for @vodafoneCash.
  ///
  /// In en, this message translates to:
  /// **'Vodafone cash'**
  String get vodafoneCash;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warranty;

  /// No description provided for @weHadSentYourDataToGetReviewedKindlyWait.
  ///
  /// In en, this message translates to:
  /// **'We had sent your data to get reviewed. Kindly wait.'**
  String get weHadSentYourDataToGetReviewedKindlyWait;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @weSentASecurityCode.
  ///
  /// In en, this message translates to:
  /// **'We sent a security code to'**
  String get weSentASecurityCode;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @withdrawMeathods.
  ///
  /// In en, this message translates to:
  /// **'withdraw Methods'**
  String get withdrawMeathods;

  /// No description provided for @witth.
  ///
  /// In en, this message translates to:
  /// **'With'**
  String get witth;

  /// No description provided for @writeYourCommentHere.
  ///
  /// In en, this message translates to:
  /// **'Write your comment here'**
  String get writeYourCommentHere;

  /// No description provided for @writeYourProblem.
  ///
  /// In en, this message translates to:
  /// **'Write your problem'**
  String get writeYourProblem;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @youAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are currently offline. You won’t be able to receive any rides until you switch back to online mode!'**
  String get youAreOffline;

  /// No description provided for @youCanNowStartYourFirstJourneyEnjoyIt.
  ///
  /// In en, this message translates to:
  /// **'you can now start your first journey\n enjoy it'**
  String get youCanNowStartYourFirstJourneyEnjoyIt;

  /// No description provided for @youGot.
  ///
  /// In en, this message translates to:
  /// **'You got'**
  String get youGot;

  /// No description provided for @youHave.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get youHave;

  /// No description provided for @youHaveNtReceivedYourCodeYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t received your code yet?'**
  String get youHaveNtReceivedYourCodeYet;

  /// No description provided for @youMayNeedToCheck.
  ///
  /// In en, this message translates to:
  /// **'you may need to check your junk or spam folder'**
  String get youMayNeedToCheck;

  /// No description provided for @youMustEnterThePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'you must enter the Phone number'**
  String get youMustEnterThePhoneNumber;

  /// No description provided for @youMustSelectCity.
  ///
  /// In en, this message translates to:
  /// **'You Must Select Governate'**
  String get youMustSelectCity;

  /// No description provided for @youMustSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'You Must Select Country'**
  String get youMustSelectCountry;

  /// No description provided for @youMustVerifyYourEmailToComplete.
  ///
  /// In en, this message translates to:
  /// **'You must verify your email to complete this action.'**
  String get youMustVerifyYourEmailToComplete;

  /// No description provided for @youReceived.
  ///
  /// In en, this message translates to:
  /// **'You received'**
  String get youReceived;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'your account'**
  String get yourAccount;

  /// No description provided for @yourPaperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Data is currently being reviewed, and you will be responded to as soon as possible'**
  String get yourPaperSubtitle;

  /// No description provided for @yourPaperTitle.
  ///
  /// In en, this message translates to:
  /// **'Data is currently being reviewed'**
  String get yourPaperTitle;

  /// No description provided for @pleaseWriteYourProblem.
  ///
  /// In en, this message translates to:
  /// **'Please write your problem'**
  String get pleaseWriteYourProblem;

  /// No description provided for @pleaseSelectProblemType.
  ///
  /// In en, this message translates to:
  /// **'Please select problem type'**
  String get pleaseSelectProblemType;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'no transactions'**
  String get noTransactions;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'no trips'**
  String get noTrips;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get tripDetails;

  /// No description provided for @youCantRateThisTrip.
  ///
  /// In en, this message translates to:
  /// **'You can\'t rate this trip'**
  String get youCantRateThisTrip;

  /// No description provided for @paymentAddress.
  ///
  /// In en, this message translates to:
  /// **'Payment Address'**
  String get paymentAddress;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @accountDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully'**
  String get accountDeletedSuccessfully;

  /// No description provided for @selectTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Select Time Zone'**
  String get selectTimeZone;

  /// No description provided for @noTripsAtThisTimeZone.
  ///
  /// In en, this message translates to:
  /// **'No trips at this time zone'**
  String get noTripsAtThisTimeZone;

  /// No description provided for @trip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get trip;

  /// No description provided for @no_chats_available.
  ///
  /// In en, this message translates to:
  /// **'No chats available'**
  String get no_chats_available;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnection;

  /// No description provided for @please_check_your_internet_connection.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection\n and try again'**
  String get please_check_your_internet_connection;

  /// No description provided for @startTheTrip.
  ///
  /// In en, this message translates to:
  /// **'Start the trip'**
  String get startTheTrip;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @yourPhone.
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get yourPhone;

  /// No description provided for @pleaseSelectVehicleBrand.
  ///
  /// In en, this message translates to:
  /// **'Please select vehicle brand'**
  String get pleaseSelectVehicleBrand;

  /// No description provided for @pleaseEnterCompletePlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter the complete plate number'**
  String get pleaseEnterCompletePlateNumber;

  /// No description provided for @pleaseUploadInspectionPapers.
  ///
  /// In en, this message translates to:
  /// **'Please upload inspection papers'**
  String get pleaseUploadInspectionPapers;

  /// No description provided for @allUpdatesAccepted.
  ///
  /// In en, this message translates to:
  /// **'All updates have been accepted!'**
  String get allUpdatesAccepted;

  /// No description provided for @redirectingToWaitingPage.
  ///
  /// In en, this message translates to:
  /// **'Redirecting to waiting page...'**
  String get redirectingToWaitingPage;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Data Available'**
  String get noDataAvailable;

  /// No description provided for @unknownStep.
  ///
  /// In en, this message translates to:
  /// **'Unknown step'**
  String get unknownStep;

  /// No description provided for @noEditableFieldsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No editable fields available'**
  String get noEditableFieldsAvailable;

  /// No description provided for @pleaseEnterPhoneOrPaymentAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number or payment address'**
  String get pleaseEnterPhoneOrPaymentAddress;

  /// No description provided for @confirmUpdate.
  ///
  /// In en, this message translates to:
  /// **'Confirm Update'**
  String get confirmUpdate;

  /// No description provided for @areYouSureToSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to save the changes?'**
  String get areYouSureToSaveChanges;

  /// No description provided for @accountWillBeSentForReview.
  ///
  /// In en, this message translates to:
  /// **'Your account will be sent for review by management and your account will be temporarily suspended until management approves the changes'**
  String get accountWillBeSentForReview;

  /// No description provided for @noChangesMadeToSave.
  ///
  /// In en, this message translates to:
  /// **'No changes have been made to save'**
  String get noChangesMadeToSave;

  /// No description provided for @failedToLoadProblemTypes.
  ///
  /// In en, this message translates to:
  /// **'Failed to load problem types'**
  String get failedToLoadProblemTypes;

  /// No description provided for @cannotReceiveTripsUntilOnline.
  ///
  /// In en, this message translates to:
  /// **'You cannot receive trips until you go online. Tap the switch in the top left to go online.'**
  String get cannotReceiveTripsUntilOnline;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @voiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @youAreCurrentlyActive.
  ///
  /// In en, this message translates to:
  /// **'You are currently active'**
  String get youAreCurrentlyActive;

  /// No description provided for @cannotChangeAvailabilityWhileOnTrip.
  ///
  /// In en, this message translates to:
  /// **'Cannot change availability while on active trip'**
  String get cannotChangeAvailabilityWhileOnTrip;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @openingGoogleMapsToLocation.
  ///
  /// In en, this message translates to:
  /// **'Opening Google Maps to {locationName}'**
  String openingGoogleMapsToLocation(String locationName);

  /// No description provided for @openingGoogleMapsToCustomerLocation.
  ///
  /// In en, this message translates to:
  /// **'Opening Google Maps to customer location'**
  String get openingGoogleMapsToCustomerLocation;

  /// No description provided for @openingGoogleMapsToDestination.
  ///
  /// In en, this message translates to:
  /// **'Opening Google Maps to destination'**
  String get openingGoogleMapsToDestination;

  /// No description provided for @failedToOpenGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Failed to open Google Maps application'**
  String get failedToOpenGoogleMaps;

  /// No description provided for @errorOpeningMap.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while opening the map'**
  String get errorOpeningMap;

  /// No description provided for @noActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'No active trip'**
  String get noActiveTrip;

  /// No description provided for @invalidTripState.
  ///
  /// In en, this message translates to:
  /// **'Invalid trip state'**
  String get invalidTripState;

  /// No description provided for @customerPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Customer location (pickup point)'**
  String get customerPickupLocation;

  /// No description provided for @finalDestination.
  ///
  /// In en, this message translates to:
  /// **'Final destination'**
  String get finalDestination;

  /// No description provided for @ratingSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Rating submitted successfully'**
  String get ratingSubmittedSuccessfully;

  /// No description provided for @failedToSubmitRating.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit rating'**
  String get failedToSubmitRating;

  /// No description provided for @complaintSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Complaint submitted successfully'**
  String get complaintSubmittedSuccessfully;

  /// No description provided for @failedToSubmitComplaint.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit complaint'**
  String get failedToSubmitComplaint;

  /// No description provided for @pleaseEnableGpsToDetermineLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enable GPS to determine your current location'**
  String get pleaseEnableGpsToDetermineLocation;

  /// No description provided for @locationPermissionDeniedPermanently.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied permanently'**
  String get locationPermissionDeniedPermanently;

  /// No description provided for @openSettingsToEnableLocationAccess.
  ///
  /// In en, this message translates to:
  /// **'Open Settings to enable access to your location.'**
  String get openSettingsToEnableLocationAccess;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @session_expired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get session_expired;

  /// No description provided for @fail_to_send_message.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message. Please try again.'**
  String get fail_to_send_message;

  /// No description provided for @allow_microphone_access.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access'**
  String get allow_microphone_access;

  /// No description provided for @fail_to_select_image.
  ///
  /// In en, this message translates to:
  /// **'Fail to select image. Please try again.'**
  String get fail_to_select_image;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get recording;

  /// No description provided for @dragToCancel.
  ///
  /// In en, this message translates to:
  /// **'Drag to cancel'**
  String get dragToCancel;

  /// No description provided for @fail_to_load_image.
  ///
  /// In en, this message translates to:
  /// **' Fail to load image'**
  String get fail_to_load_image;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications Yet'**
  String get noNotifications;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your Location'**
  String get yourLocation;

  /// No description provided for @youAreHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get youAreHere;

  /// No description provided for @pickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get pickupLocation;

  /// No description provided for @pickupCustomer.
  ///
  /// In en, this message translates to:
  /// **'Pickup Customer'**
  String get pickupCustomer;

  /// No description provided for @destinationLocation.
  ///
  /// In en, this message translates to:
  /// **'Destination Location'**
  String get destinationLocation;

  /// No description provided for @tripDestination.
  ///
  /// In en, this message translates to:
  /// **'Trip Destination'**
  String get tripDestination;

  /// No description provided for @usingDefaultLocation.
  ///
  /// In en, this message translates to:
  /// **'Using default location'**
  String get usingDefaultLocation;

  /// No description provided for @failedToStartLocationTracking.
  ///
  /// In en, this message translates to:
  /// **'Failed to start location tracking'**
  String get failedToStartLocationTracking;

  /// No description provided for @failedToFetchRoute.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch route'**
  String get failedToFetchRoute;

  /// No description provided for @phone_number_invalid.
  ///
  /// In en, this message translates to:
  /// **'Number must start with 010, 011, 012, or 015'**
  String get phone_number_invalid;

  /// No description provided for @must_be_11_digits.
  ///
  /// In en, this message translates to:
  /// **'phone number must be 11 digits long'**
  String get must_be_11_digits;

  /// No description provided for @trip_Started.
  ///
  /// In en, this message translates to:
  /// **'Trip started'**
  String get trip_Started;

  /// No description provided for @tripEnded.
  ///
  /// In en, this message translates to:
  /// **'Trip ended'**
  String get tripEnded;

  /// No description provided for @driverArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrival confirmed'**
  String get driverArrived;

  /// No description provided for @destinationReached.
  ///
  /// In en, this message translates to:
  /// **'Destination reached'**
  String get destinationReached;

  /// No description provided for @newStopAdded.
  ///
  /// In en, this message translates to:
  /// **'New stop added'**
  String get newStopAdded;

  /// No description provided for @destinationChanged.
  ///
  /// In en, this message translates to:
  /// **'Destination changed'**
  String get destinationChanged;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @updateYourPersonalDataToContinue.
  ///
  /// In en, this message translates to:
  /// **'Update your personal data to continue'**
  String get updateYourPersonalDataToContinue;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @tripID.
  ///
  /// In en, this message translates to:
  /// **'Trip ID'**
  String get tripID;

  /// No description provided for @tripWith.
  ///
  /// In en, this message translates to:
  /// **'Trip with'**
  String get tripWith;

  /// No description provided for @paymentInformation.
  ///
  /// In en, this message translates to:
  /// **'Payment Information'**
  String get paymentInformation;

  /// No description provided for @dropOffAt.
  ///
  /// In en, this message translates to:
  /// **'Drop off at'**
  String get dropOffAt;

  /// No description provided for @baseFare.
  ///
  /// In en, this message translates to:
  /// **'Base fare'**
  String get baseFare;

  /// No description provided for @waitingTime.
  ///
  /// In en, this message translates to:
  /// **'Waiting time'**
  String get waitingTime;

  /// No description provided for @discountCharge.
  ///
  /// In en, this message translates to:
  /// **'Discount charge'**
  String get discountCharge;

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get serviceFee;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get totalEarnings;

  /// No description provided for @earningsChart.
  ///
  /// In en, this message translates to:
  /// **'Earnings Chart'**
  String get earningsChart;

  /// No description provided for @youReceivedTip.
  ///
  /// In en, this message translates to:
  /// **'Great Jop! You Received Tip'**
  String get youReceivedTip;

  /// No description provided for @tripDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tripDuration;

  /// No description provided for @complain.
  ///
  /// In en, this message translates to:
  /// **'Complain'**
  String get complain;

  /// No description provided for @newRideRequest.
  ///
  /// In en, this message translates to:
  /// **'New ride request'**
  String get newRideRequest;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @arrivingIn.
  ///
  /// In en, this message translates to:
  /// **'Arriving in'**
  String get arrivingIn;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrived;

  /// No description provided for @waitingDescription1.
  ///
  /// In en, this message translates to:
  /// **'Free waiting time :'**
  String get waitingDescription1;

  /// No description provided for @waitingDescription2.
  ///
  /// In en, this message translates to:
  /// **'charges starts after that'**
  String get waitingDescription2;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for'**
  String get waitingFor;

  /// No description provided for @continueTrip.
  ///
  /// In en, this message translates to:
  /// **'Continue trip'**
  String get continueTrip;

  /// No description provided for @cancelTrip.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get cancelTrip;

  /// No description provided for @endTrip.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get endTrip;

  /// No description provided for @stopLocation.
  ///
  /// In en, this message translates to:
  /// **'Stop location'**
  String get stopLocation;

  /// No description provided for @cancelReason1.
  ///
  /// In en, this message translates to:
  /// **'Passenger delayed too long'**
  String get cancelReason1;

  /// No description provided for @cancelReason2.
  ///
  /// In en, this message translates to:
  /// **'Passenger requested cancellation'**
  String get cancelReason2;

  /// No description provided for @cancelReason3.
  ///
  /// In en, this message translates to:
  /// **'Emergency circumstances'**
  String get cancelReason3;

  /// No description provided for @startTripFlow.
  ///
  /// In en, this message translates to:
  /// **'Start Trip Flow'**
  String get startTripFlow;

  /// No description provided for @todaysEarnings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s\n Earnings'**
  String get todaysEarnings;

  /// No description provided for @bmwCar.
  ///
  /// In en, this message translates to:
  /// **'BMW Car'**
  String get bmwCar;

  /// No description provided for @johnyTheo.
  ///
  /// In en, this message translates to:
  /// **'Johny Theo'**
  String get johnyTheo;

  /// No description provided for @zipCode.
  ///
  /// In en, this message translates to:
  /// **'Zip Code'**
  String get zipCode;

  /// No description provided for @modelYear.
  ///
  /// In en, this message translates to:
  /// **'Model Year'**
  String get modelYear;

  /// No description provided for @modelType.
  ///
  /// In en, this message translates to:
  /// **'Model Type'**
  String get modelType;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get insurance;

  /// No description provided for @registration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get registration;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @rejectScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your information has been\n rejected by the administration.\nfor the following reasons'**
  String get rejectScreenSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
