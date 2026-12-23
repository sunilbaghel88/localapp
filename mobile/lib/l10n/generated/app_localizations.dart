import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LocalApp'**
  String get appTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get addNew;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedToLoad;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed'**
  String get requestFailed;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get amountRequired;

  /// No description provided for @remarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarks;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get nameRequired;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get nameIsRequired;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @mobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile *'**
  String get mobileRequired;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @shopRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop *'**
  String get shopRequired;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @customerRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer *'**
  String get customerRequired;

  /// No description provided for @partner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get partner;

  /// No description provided for @partners.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get partners;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @qtyRequired.
  ///
  /// In en, this message translates to:
  /// **'Qty *'**
  String get qtyRequired;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @priceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price *'**
  String get priceRequired;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand total'**
  String get grandTotal;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @shipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeRequired.
  ///
  /// In en, this message translates to:
  /// **'Type *'**
  String get typeRequired;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @modeRequired.
  ///
  /// In en, this message translates to:
  /// **'Mode *'**
  String get modeRequired;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @upi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get upi;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @cheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get cheque;

  /// No description provided for @debit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get debit;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @shipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get shipped;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get refunded;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @published.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get published;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @loggedOutSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Logged out successfully'**
  String get loggedOutSuccessfully;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @enterValidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get enterValidMobile;

  /// No description provided for @enter10DigitMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number.'**
  String get enter10DigitMobile;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @otpMustBe6Digits.
  ///
  /// In en, this message translates to:
  /// **'OTP must be 6 digits'**
  String get otpMustBe6Digits;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter first name'**
  String get enterFirstName;

  /// No description provided for @enterLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter last name'**
  String get enterLastName;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get enterMobileNumber;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get enterValidAmount;

  /// No description provided for @enterRewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Enter reward points.'**
  String get enterRewardPoints;

  /// No description provided for @enterValidPoints.
  ///
  /// In en, this message translates to:
  /// **'Enter valid points'**
  String get enterValidPoints;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @useAtLeast8Characters.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get useAtLeast8Characters;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get enterTitle;

  /// No description provided for @enterMeetingDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter meeting details'**
  String get enterMeetingDetails;

  /// No description provided for @enterProductNameFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter the product name first'**
  String get enterProductNameFirst;

  /// No description provided for @enterMarginZeroOrMore.
  ///
  /// In en, this message translates to:
  /// **'Enter a margin of 0 or more'**
  String get enterMarginZeroOrMore;

  /// No description provided for @enterValidNumberMin1.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number (>= 1)'**
  String get enterValidNumberMin1;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @welcomeComma.
  ///
  /// In en, this message translates to:
  /// **'Welcome,'**
  String get welcomeComma;

  /// No description provided for @loginWithMobile.
  ///
  /// In en, this message translates to:
  /// **'Login with your mobile number'**
  String get loginWithMobile;

  /// No description provided for @loginWithEmailPassword.
  ///
  /// In en, this message translates to:
  /// **'Login with your email and password'**
  String get loginWithEmailPassword;

  /// No description provided for @emailLogin.
  ///
  /// In en, this message translates to:
  /// **'Email login'**
  String get emailLogin;

  /// No description provided for @getOtp.
  ///
  /// In en, this message translates to:
  /// **'GET OTP'**
  String get getOtp;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'RESEND OTP'**
  String get resendOtp;

  /// No description provided for @resendOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtpTitle;

  /// No description provided for @verifyAndLogin.
  ///
  /// In en, this message translates to:
  /// **'VERIFY & LOGIN'**
  String get verifyAndLogin;

  /// No description provided for @registerYourself.
  ///
  /// In en, this message translates to:
  /// **'REGISTER YOURSELF'**
  String get registerYourself;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'CREATE ACCOUNT'**
  String get createAccount;

  /// No description provided for @alreadyRegisteredLogin.
  ///
  /// In en, this message translates to:
  /// **'Already registered? Login'**
  String get alreadyRegisteredLogin;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to your mobile number'**
  String get otpSent;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @otpLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'OTP login failed'**
  String get otpLoginFailed;

  /// No description provided for @failedToSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Failed to send OTP'**
  String get failedToSendOtp;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get registrationFailed;

  /// No description provided for @smsLogin.
  ///
  /// In en, this message translates to:
  /// **'SMS Login'**
  String get smsLogin;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @enterMobileNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile Number'**
  String get enterMobileNumberTitle;

  /// No description provided for @eShop.
  ///
  /// In en, this message translates to:
  /// **'E-Shop'**
  String get eShop;

  /// No description provided for @createOrder.
  ///
  /// In en, this message translates to:
  /// **'Create Order'**
  String get createOrder;

  /// No description provided for @createOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get createOrderTitle;

  /// No description provided for @manageOrders.
  ///
  /// In en, this message translates to:
  /// **'Manage Orders'**
  String get manageOrders;

  /// No description provided for @offlineBillsLedger.
  ///
  /// In en, this message translates to:
  /// **'Offline bills ledger'**
  String get offlineBillsLedger;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @rewardRedemption.
  ///
  /// In en, this message translates to:
  /// **'Reward Redemption'**
  String get rewardRedemption;

  /// No description provided for @rewardRedemptions.
  ///
  /// In en, this message translates to:
  /// **'Reward Redemptions'**
  String get rewardRedemptions;

  /// No description provided for @uploadPurchaseInvoice.
  ///
  /// In en, this message translates to:
  /// **'Upload Purchase Invoice'**
  String get uploadPurchaseInvoice;

  /// No description provided for @purchaseHistory.
  ///
  /// In en, this message translates to:
  /// **'Purchase History'**
  String get purchaseHistory;

  /// No description provided for @manageShops.
  ///
  /// In en, this message translates to:
  /// **'Manage Shops'**
  String get manageShops;

  /// No description provided for @productsSearch.
  ///
  /// In en, this message translates to:
  /// **'Products Search'**
  String get productsSearch;

  /// No description provided for @manageProducts.
  ///
  /// In en, this message translates to:
  /// **'Manage Products'**
  String get manageProducts;

  /// No description provided for @suppliersAndMargins.
  ///
  /// In en, this message translates to:
  /// **'Suppliers & margins'**
  String get suppliersAndMargins;

  /// No description provided for @customersAndPartners.
  ///
  /// In en, this message translates to:
  /// **'Customers & Partners'**
  String get customersAndPartners;

  /// No description provided for @assignUserTypes.
  ///
  /// In en, this message translates to:
  /// **'Assign user types'**
  String get assignUserTypes;

  /// No description provided for @assignUserTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign User Types'**
  String get assignUserTypesTitle;

  /// No description provided for @meetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get meetings;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Photo Gallery'**
  String get photoGallery;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @rewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Reward Points'**
  String get rewardPoints;

  /// No description provided for @rewardPointsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reward points'**
  String get rewardPointsLabel;

  /// No description provided for @rewardPointsRequired.
  ///
  /// In en, this message translates to:
  /// **'Reward points *'**
  String get rewardPointsRequired;

  /// No description provided for @productsSearchCaps.
  ///
  /// In en, this message translates to:
  /// **'PRODUCTS SEARCH'**
  String get productsSearchCaps;

  /// No description provided for @myPurchaseCaps.
  ///
  /// In en, this message translates to:
  /// **'MY PURCHASE'**
  String get myPurchaseCaps;

  /// No description provided for @createOrderCaps.
  ///
  /// In en, this message translates to:
  /// **'CREATE ORDER'**
  String get createOrderCaps;

  /// No description provided for @redeemPointsCaps.
  ///
  /// In en, this message translates to:
  /// **'REDEEM POINTS'**
  String get redeemPointsCaps;

  /// No description provided for @meetingsCaps.
  ///
  /// In en, this message translates to:
  /// **'MEETINGS'**
  String get meetingsCaps;

  /// No description provided for @contactUsCaps.
  ///
  /// In en, this message translates to:
  /// **'CONTACT US'**
  String get contactUsCaps;

  /// No description provided for @galleryCaps.
  ///
  /// In en, this message translates to:
  /// **'GALLERY'**
  String get galleryCaps;

  /// No description provided for @loyaltyProgram.
  ///
  /// In en, this message translates to:
  /// **'LOYALTY PROGRAM'**
  String get loyaltyProgram;

  /// No description provided for @eShopCaps.
  ///
  /// In en, this message translates to:
  /// **'E-SHOP'**
  String get eShopCaps;

  /// No description provided for @rewardsCaps.
  ///
  /// In en, this message translates to:
  /// **'REWARDS'**
  String get rewardsCaps;

  /// No description provided for @featuredCaps.
  ///
  /// In en, this message translates to:
  /// **'FEATURED'**
  String get featuredCaps;

  /// No description provided for @earnExclusiveRewards.
  ///
  /// In en, this message translates to:
  /// **'Earn exclusive rewards on every purchase'**
  String get earnExclusiveRewards;

  /// No description provided for @shopFromTrustedSellers.
  ///
  /// In en, this message translates to:
  /// **'Shop from trusted local sellers'**
  String get shopFromTrustedSellers;

  /// No description provided for @redeemPointsWithShops.
  ///
  /// In en, this message translates to:
  /// **'Redeem points with participating shops'**
  String get redeemPointsWithShops;

  /// No description provided for @pleaseLoginProfile.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your profile.'**
  String get pleaseLoginProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @couldNotUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not update profile'**
  String get couldNotUpdateProfile;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdated;

  /// No description provided for @couldNotUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Could not update password'**
  String get couldNotUpdatePassword;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Current password *'**
  String get currentPasswordRequired;

  /// No description provided for @newPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'New password *'**
  String get newPasswordRequired;

  /// No description provided for @confirmNewPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password *'**
  String get confirmNewPasswordRequired;

  /// No description provided for @welcomeToEshop.
  ///
  /// In en, this message translates to:
  /// **'Welcome to E-Shop'**
  String get welcomeToEshop;

  /// No description provided for @discoverAmazingProducts.
  ///
  /// In en, this message translates to:
  /// **'Discover amazing products from trusted sellers'**
  String get discoverAmazingProducts;

  /// No description provided for @shopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by Category'**
  String get shopByCategory;

  /// No description provided for @featuredProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured Products'**
  String get featuredProducts;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop Now'**
  String get shopNow;

  /// No description provided for @browseProducts.
  ///
  /// In en, this message translates to:
  /// **'Browse products'**
  String get browseProducts;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetails;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get productNotFound;

  /// No description provided for @noFeaturedProducts.
  ///
  /// In en, this message translates to:
  /// **'No featured products yet.'**
  String get noFeaturedProducts;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @noProductsMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No products match your search'**
  String get noProductsMatchSearch;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchProducts;

  /// No description provided for @searchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search products... (Name, Brand, etc.)'**
  String get searchProductsHint;

  /// No description provided for @relatedProducts.
  ///
  /// In en, this message translates to:
  /// **'Related Products'**
  String get relatedProducts;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get addedToCart;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get viewCart;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get yourCartIsEmpty;

  /// No description provided for @pleaseLoginCart.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your cart.'**
  String get pleaseLoginCart;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @placeOrderLower.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get placeOrderLower;

  /// No description provided for @orderPlacedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Order placed successfully'**
  String get orderPlacedSuccessfully;

  /// No description provided for @chooseVariant.
  ///
  /// In en, this message translates to:
  /// **'Choose variant'**
  String get chooseVariant;

  /// No description provided for @chooseShippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose shipping address'**
  String get chooseShippingAddress;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get shippingAddress;

  /// No description provided for @shippingAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Shipping Address'**
  String get shippingAddressTitle;

  /// No description provided for @addShippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Add shipping address'**
  String get addShippingAddress;

  /// No description provided for @pleaseSelectAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select an address'**
  String get pleaseSelectAddress;

  /// No description provided for @noAddressAddOne.
  ///
  /// In en, this message translates to:
  /// **'No address found. Add one to continue home delivery.'**
  String get noAddressAddOne;

  /// No description provided for @deliveryMethodRequired.
  ///
  /// In en, this message translates to:
  /// **'Delivery method *'**
  String get deliveryMethodRequired;

  /// No description provided for @homeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Home Delivery'**
  String get homeDelivery;

  /// No description provided for @pickupAtShop.
  ///
  /// In en, this message translates to:
  /// **'Pickup at Shop'**
  String get pickupAtShop;

  /// No description provided for @notRequiredForPickup.
  ///
  /// In en, this message translates to:
  /// **'Not required for pickup at shop'**
  String get notRequiredForPickup;

  /// No description provided for @shippingAddressRequiredHome.
  ///
  /// In en, this message translates to:
  /// **'Shipping address is required for home delivery.'**
  String get shippingAddressRequiredHome;

  /// No description provided for @atTheTimeOfOrder.
  ///
  /// In en, this message translates to:
  /// **'At the time of order'**
  String get atTheTimeOfOrder;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderDetails;

  /// No description provided for @orderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get orderDate;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order status'**
  String get orderStatus;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get paymentStatus;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @updateOrder.
  ///
  /// In en, this message translates to:
  /// **'Update Order'**
  String get updateOrder;

  /// No description provided for @orderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order updated'**
  String get orderUpdated;

  /// No description provided for @deliveryAgentRequired.
  ///
  /// In en, this message translates to:
  /// **'Delivery agent *'**
  String get deliveryAgentRequired;

  /// No description provided for @chooseDeliveryAgent.
  ///
  /// In en, this message translates to:
  /// **'Choose delivery agent'**
  String get chooseDeliveryAgent;

  /// No description provided for @addNewDeliveryAgent.
  ///
  /// In en, this message translates to:
  /// **'Add new delivery agent'**
  String get addNewDeliveryAgent;

  /// No description provided for @deliveryAgentAdded.
  ///
  /// In en, this message translates to:
  /// **'Delivery agent added and linked to this shop.'**
  String get deliveryAgentAdded;

  /// No description provided for @selectDeliveryAgentHome.
  ///
  /// In en, this message translates to:
  /// **'Select a delivery agent for home delivery.'**
  String get selectDeliveryAgentHome;

  /// No description provided for @deliveryChargeRequired.
  ///
  /// In en, this message translates to:
  /// **'Delivery charge *'**
  String get deliveryChargeRequired;

  /// No description provided for @deliveryChargeCannotBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Delivery charge cannot be negative.'**
  String get deliveryChargeCannotBeNegative;

  /// No description provided for @noElectricianLinked.
  ///
  /// In en, this message translates to:
  /// **'No electrician linked to this order.'**
  String get noElectricianLinked;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add new address'**
  String get addNewAddress;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get editAddress;

  /// No description provided for @newAddress.
  ///
  /// In en, this message translates to:
  /// **'New address'**
  String get newAddress;

  /// No description provided for @addressAdded.
  ///
  /// In en, this message translates to:
  /// **'Address added.'**
  String get addressAdded;

  /// No description provided for @noAddressesSaved.
  ///
  /// In en, this message translates to:
  /// **'No addresses saved'**
  String get noAddressesSaved;

  /// No description provided for @deleteAddressQ.
  ///
  /// In en, this message translates to:
  /// **'Delete address?'**
  String get deleteAddressQ;

  /// No description provided for @setAsDefaultForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Set as default for this customer'**
  String get setAsDefaultForCustomer;

  /// No description provided for @setDefault.
  ///
  /// In en, this message translates to:
  /// **'Set default'**
  String get setDefault;

  /// No description provided for @addressLine1.
  ///
  /// In en, this message translates to:
  /// **'Address line 1'**
  String get addressLine1;

  /// No description provided for @addressLine1Required.
  ///
  /// In en, this message translates to:
  /// **'Address line 1 *'**
  String get addressLine1Required;

  /// No description provided for @addressLine2.
  ///
  /// In en, this message translates to:
  /// **'Address line 2'**
  String get addressLine2;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @cityRequired.
  ///
  /// In en, this message translates to:
  /// **'City *'**
  String get cityRequired;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @stateRequired.
  ///
  /// In en, this message translates to:
  /// **'State *'**
  String get stateRequired;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @countryRequired.
  ///
  /// In en, this message translates to:
  /// **'Country *'**
  String get countryRequired;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCode;

  /// No description provided for @postalCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Postal code *'**
  String get postalCodeRequired;

  /// No description provided for @fillRequiredAddressFields.
  ///
  /// In en, this message translates to:
  /// **'Fill all required address fields.'**
  String get fillRequiredAddressFields;

  /// No description provided for @addressHintExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, Site'**
  String get addressHintExample;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @addPartner.
  ///
  /// In en, this message translates to:
  /// **'Add partner'**
  String get addPartner;

  /// No description provided for @addNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add new customer'**
  String get addNewCustomer;

  /// No description provided for @addNewPartner.
  ///
  /// In en, this message translates to:
  /// **'Add new partner'**
  String get addNewPartner;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @editPartner.
  ///
  /// In en, this message translates to:
  /// **'Edit partner'**
  String get editPartner;

  /// No description provided for @customerAdded.
  ///
  /// In en, this message translates to:
  /// **'Customer added.'**
  String get customerAdded;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get noCustomersYet;

  /// No description provided for @noPartnersYet.
  ///
  /// In en, this message translates to:
  /// **'No partners yet.'**
  String get noPartnersYet;

  /// No description provided for @searchNameOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Search name or mobile'**
  String get searchNameOrMobile;

  /// No description provided for @searchNameEmailPhone.
  ///
  /// In en, this message translates to:
  /// **'Search name, email or phone'**
  String get searchNameEmailPhone;

  /// No description provided for @searchNamePhoneEmail.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, or email'**
  String get searchNamePhoneEmail;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @unselectAll.
  ///
  /// In en, this message translates to:
  /// **'Unselect all'**
  String get unselectAll;

  /// No description provided for @bulkSmsHistory.
  ///
  /// In en, this message translates to:
  /// **'Bulk SMS history'**
  String get bulkSmsHistory;

  /// No description provided for @bulkSmsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk SMS History'**
  String get bulkSmsHistoryTitle;

  /// No description provided for @noBulkSmsYet.
  ///
  /// In en, this message translates to:
  /// **'No bulk SMS sent yet.'**
  String get noBulkSmsYet;

  /// No description provided for @noCustomSmsTemplates.
  ///
  /// In en, this message translates to:
  /// **'No custom SMS templates. Ask admin to add one.'**
  String get noCustomSmsTemplates;

  /// No description provided for @sendSms.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get sendSms;

  /// No description provided for @smsTemplate.
  ///
  /// In en, this message translates to:
  /// **'SMS template'**
  String get smsTemplate;

  /// No description provided for @smsDetails.
  ///
  /// In en, this message translates to:
  /// **'SMS details'**
  String get smsDetails;

  /// No description provided for @recipients.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get recipients;

  /// No description provided for @partnerType.
  ///
  /// In en, this message translates to:
  /// **'Partner type'**
  String get partnerType;

  /// No description provided for @partnerTypes.
  ///
  /// In en, this message translates to:
  /// **'Partner types'**
  String get partnerTypes;

  /// No description provided for @leaveEmptyKeepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep them as a customer.'**
  String get leaveEmptyKeepCustomer;

  /// No description provided for @leaveEmptyTreatAsCustomer.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to treat this user as a Customer. Multiple types are allowed.'**
  String get leaveEmptyTreatAsCustomer;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsersFound;

  /// No description provided for @saveTypes.
  ///
  /// In en, this message translates to:
  /// **'Save types'**
  String get saveTypes;

  /// No description provided for @couldNotLoadUserTypes.
  ///
  /// In en, this message translates to:
  /// **'Could not load user types: {error}'**
  String couldNotLoadUserTypes(String error);

  /// No description provided for @couldNotSaveTypes.
  ///
  /// In en, this message translates to:
  /// **'Could not save types: {error}'**
  String couldNotSaveTypes(String error);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @sendSmsCount.
  ///
  /// In en, this message translates to:
  /// **'Send SMS ({count})'**
  String sendSmsCount(int count);

  /// No description provided for @sendSmsToKind.
  ///
  /// In en, this message translates to:
  /// **'Send SMS to {count} {kind}'**
  String sendSmsToKind(int count, String kind);

  /// No description provided for @sentFailedSkipped.
  ///
  /// In en, this message translates to:
  /// **'Sent {sent}. Failed {failed}. Skipped {skipped}.'**
  String sentFailedSkipped(int sent, int failed, int skipped);

  /// No description provided for @sentCount.
  ///
  /// In en, this message translates to:
  /// **'Sent {count}'**
  String sentCount(String count);

  /// No description provided for @offlineBill.
  ///
  /// In en, this message translates to:
  /// **'Offline bill'**
  String get offlineBill;

  /// No description provided for @addOfflineBill.
  ///
  /// In en, this message translates to:
  /// **'Add offline bill'**
  String get addOfflineBill;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get addBill;

  /// No description provided for @saveBill.
  ///
  /// In en, this message translates to:
  /// **'Save bill'**
  String get saveBill;

  /// No description provided for @offlineBillSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline bill saved.'**
  String get offlineBillSaved;

  /// No description provided for @noOfflineBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No offline bills yet'**
  String get noOfflineBillsYet;

  /// No description provided for @noCustomersMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No customers match your search'**
  String get noCustomersMatchSearch;

  /// No description provided for @searchCustomerPhoneOrder.
  ///
  /// In en, this message translates to:
  /// **'Search by customer, phone, or order number'**
  String get searchCustomerPhoneOrder;

  /// No description provided for @billCopyImageRequired.
  ///
  /// In en, this message translates to:
  /// **'Bill copy image *'**
  String get billCopyImageRequired;

  /// No description provided for @uploadOfflineBillCopy.
  ///
  /// In en, this message translates to:
  /// **'Upload offline bill copy'**
  String get uploadOfflineBillCopy;

  /// No description provided for @uploadTheOfflineBillCopy.
  ///
  /// In en, this message translates to:
  /// **'Upload the offline bill copy.'**
  String get uploadTheOfflineBillCopy;

  /// No description provided for @selectShop.
  ///
  /// In en, this message translates to:
  /// **'Select a shop.'**
  String get selectShop;

  /// No description provided for @selectOrAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select or add a customer.'**
  String get selectOrAddCustomer;

  /// No description provided for @selectPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Select a payment mode.'**
  String get selectPaymentMode;

  /// No description provided for @selectPartnerToGrant.
  ///
  /// In en, this message translates to:
  /// **'Select a partner to grant reward points.'**
  String get selectPartnerToGrant;

  /// No description provided for @rewardPointsOptionalHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. If entered, select a partner to grant them.'**
  String get rewardPointsOptionalHelp;

  /// No description provided for @grantedToSelectedPartner.
  ///
  /// In en, this message translates to:
  /// **'Granted to the selected partner'**
  String get grantedToSelectedPartner;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumber;

  /// No description provided for @customerMobile.
  ///
  /// In en, this message translates to:
  /// **'Customer mobile'**
  String get customerMobile;

  /// No description provided for @closingBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get closingBalance;

  /// No description provided for @assignPartner.
  ///
  /// In en, this message translates to:
  /// **'Assign partner'**
  String get assignPartner;

  /// No description provided for @assignPartnerAndPoints.
  ///
  /// In en, this message translates to:
  /// **'Assign partner & points'**
  String get assignPartnerAndPoints;

  /// No description provided for @assignPartnerAndRewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Assign partner & reward points'**
  String get assignPartnerAndRewardPoints;

  /// No description provided for @assignRewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Assign reward points'**
  String get assignRewardPoints;

  /// No description provided for @partnerAndPointsSaved.
  ///
  /// In en, this message translates to:
  /// **'Partner and reward points saved.'**
  String get partnerAndPointsSaved;

  /// No description provided for @couldNotLoadPartnersRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load partners. Retry'**
  String get couldNotLoadPartnersRetry;

  /// No description provided for @searchPartnerHint.
  ///
  /// In en, this message translates to:
  /// **'Search partner name or phone…'**
  String get searchPartnerHint;

  /// No description provided for @selectedPartner.
  ///
  /// In en, this message translates to:
  /// **'Selected partner'**
  String get selectedPartner;

  /// No description provided for @selectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected: {label}'**
  String selectedLabel(String label);

  /// No description provided for @dueReminders.
  ///
  /// In en, this message translates to:
  /// **'Due reminders'**
  String get dueReminders;

  /// No description provided for @pendingDues.
  ///
  /// In en, this message translates to:
  /// **'Pending dues'**
  String get pendingDues;

  /// No description provided for @noCustomersPendingDues.
  ///
  /// In en, this message translates to:
  /// **'No customers with pending dues'**
  String get noCustomersPendingDues;

  /// No description provided for @noMatchingDuesCustomers.
  ///
  /// In en, this message translates to:
  /// **'No matching customers with pending dues'**
  String get noMatchingDuesCustomers;

  /// No description provided for @noCustomersWithMobileToRemind.
  ///
  /// In en, this message translates to:
  /// **'No customers with a mobile number to remind.'**
  String get noCustomersWithMobileToRemind;

  /// No description provided for @sendDuesReminder.
  ///
  /// In en, this message translates to:
  /// **'Send dues reminder'**
  String get sendDuesReminder;

  /// No description provided for @sendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get sendReminder;

  /// No description provided for @sendReminderSmsQ.
  ///
  /// In en, this message translates to:
  /// **'Send reminder SMS?'**
  String get sendReminderSmsQ;

  /// No description provided for @sendAll.
  ///
  /// In en, this message translates to:
  /// **'Send all'**
  String get sendAll;

  /// No description provided for @sendAllReminderSmsQ.
  ///
  /// In en, this message translates to:
  /// **'Send all reminder SMS?'**
  String get sendAllReminderSmsQ;

  /// No description provided for @reminderSmsSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder SMS sent.'**
  String get reminderSmsSent;

  /// No description provided for @noMobile.
  ///
  /// In en, this message translates to:
  /// **'No mobile'**
  String get noMobile;

  /// No description provided for @noMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'No mobile number'**
  String get noMobileNumber;

  /// No description provided for @sendDuesReminderTo.
  ///
  /// In en, this message translates to:
  /// **'Send a dues reminder to {name} for {amount}?'**
  String sendDuesReminderTo(String name, String amount);

  /// No description provided for @sendDuesReminderCount.
  ///
  /// In en, this message translates to:
  /// **'Send a dues reminder to {count} customer{plural}?'**
  String sendDuesReminderCount(int count, String plural);

  /// No description provided for @sentReminderSmsCount.
  ///
  /// In en, this message translates to:
  /// **'Sent {count} reminder SMS.'**
  String sentReminderSmsCount(String count);

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Due: {amount}'**
  String dueAmount(String amount);

  /// No description provided for @customerNumber.
  ///
  /// In en, this message translates to:
  /// **'Customer #{id}'**
  String customerNumber(int id);

  /// No description provided for @orderHash.
  ///
  /// In en, this message translates to:
  /// **'Order #{id}'**
  String orderHash(String id);

  /// No description provided for @orderCreated.
  ///
  /// In en, this message translates to:
  /// **'Order #{id} created'**
  String orderCreated(String id);

  /// No description provided for @qtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty: {qty}'**
  String qtyLabel(String qty);

  /// No description provided for @qtyTimes.
  ///
  /// In en, this message translates to:
  /// **'× {qty}'**
  String qtyTimes(int qty);

  /// No description provided for @rewardGrant.
  ///
  /// In en, this message translates to:
  /// **'Reward grant'**
  String get rewardGrant;

  /// No description provided for @rewardGrantsHistory.
  ///
  /// In en, this message translates to:
  /// **'Reward grants history'**
  String get rewardGrantsHistory;

  /// No description provided for @noRewardPointsYet.
  ///
  /// In en, this message translates to:
  /// **'No reward points yet.'**
  String get noRewardPointsYet;

  /// No description provided for @redemptionRequests.
  ///
  /// In en, this message translates to:
  /// **'Redemption requests'**
  String get redemptionRequests;

  /// No description provided for @noRedemptionRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No redemption requests yet.'**
  String get noRedemptionRequestsYet;

  /// No description provided for @noRequestsFound.
  ///
  /// In en, this message translates to:
  /// **'No requests found.'**
  String get noRequestsFound;

  /// No description provided for @requestRedemption.
  ///
  /// In en, this message translates to:
  /// **'Request redemption'**
  String get requestRedemption;

  /// No description provided for @redeemPoints.
  ///
  /// In en, this message translates to:
  /// **'Redeem points'**
  String get redeemPoints;

  /// No description provided for @redemptionRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Redemption request submitted.'**
  String get redemptionRequestSubmitted;

  /// No description provided for @sendRequestCashOrGift.
  ///
  /// In en, this message translates to:
  /// **'Send request to shop owner for cash or gift.'**
  String get sendRequestCashOrGift;

  /// No description provided for @availablePoints.
  ///
  /// In en, this message translates to:
  /// **'Available points'**
  String get availablePoints;

  /// No description provided for @totalPointsEarned.
  ///
  /// In en, this message translates to:
  /// **'Total points Earned'**
  String get totalPointsEarned;

  /// No description provided for @exceedsCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Exceeds current balance'**
  String get exceedsCurrentBalance;

  /// No description provided for @grantRewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Grant Reward Points'**
  String get grantRewardPoints;

  /// No description provided for @pointsToGrant.
  ///
  /// In en, this message translates to:
  /// **'Points to grant'**
  String get pointsToGrant;

  /// No description provided for @grant.
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get grant;

  /// No description provided for @granting.
  ///
  /// In en, this message translates to:
  /// **'Granting...'**
  String get granting;

  /// No description provided for @grantedRewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Granted {points} reward points'**
  String grantedRewardPoints(int points);

  /// No description provided for @grantRewardFailed.
  ///
  /// In en, this message translates to:
  /// **'Grant reward failed: {error}'**
  String grantRewardFailed(String error);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequest;

  /// No description provided for @approveFailed.
  ///
  /// In en, this message translates to:
  /// **'Approve failed'**
  String get approveFailed;

  /// No description provided for @rejectFailed.
  ///
  /// In en, this message translates to:
  /// **'Reject failed'**
  String get rejectFailed;

  /// No description provided for @enterRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Enter rejection reason'**
  String get enterRejectionReason;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get gift;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @noProductsOnThisOrder.
  ///
  /// In en, this message translates to:
  /// **'No products on this order.'**
  String get noProductsOnThisOrder;

  /// No description provided for @noProductsToReorder.
  ///
  /// In en, this message translates to:
  /// **'This order has no products to reorder.'**
  String get noProductsToReorder;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String itemsCount(int count);

  /// No description provided for @customerColon.
  ///
  /// In en, this message translates to:
  /// **'Customer: {name}'**
  String customerColon(String name);

  /// No description provided for @byName.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String byName(String name);

  /// No description provided for @loadedFromPreviousOrder.
  ///
  /// In en, this message translates to:
  /// **'Loaded from the previous order. You can add, remove, or change products and quantities before placing it.'**
  String get loadedFromPreviousOrder;

  /// No description provided for @selectCustomerFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a customer first.'**
  String get selectCustomerFirst;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select a customer.'**
  String get selectCustomer;

  /// No description provided for @selectShopFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a shop first.'**
  String get selectShopFirst;

  /// No description provided for @addAtLeastOneProductLine.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product line.'**
  String get addAtLeastOneProductLine;

  /// No description provided for @eachLineNeedsProduct.
  ///
  /// In en, this message translates to:
  /// **'Each line needs a product, variant, and quantity.'**
  String get eachLineNeedsProduct;

  /// No description provided for @addLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get addLine;

  /// No description provided for @searchAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Search & add'**
  String get searchAndAdd;

  /// No description provided for @searchProductHint.
  ///
  /// In en, this message translates to:
  /// **'Search product…'**
  String get searchProductHint;

  /// No description provided for @couldNotSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not search products.'**
  String get couldNotSearchProducts;

  /// No description provided for @noProductsMatchedRequest.
  ///
  /// In en, this message translates to:
  /// **'No products matched your request.'**
  String get noProductsMatchedRequest;

  /// No description provided for @whichOneDidYouMean.
  ///
  /// In en, this message translates to:
  /// **'Which one did you mean?'**
  String get whichOneDidYouMean;

  /// No description provided for @speakToAddProducts.
  ///
  /// In en, this message translates to:
  /// **'Speak to add products'**
  String get speakToAddProducts;

  /// No description provided for @searchAndAddAi.
  ///
  /// In en, this message translates to:
  /// **'Search & add products using AI'**
  String get searchAndAddAi;

  /// No description provided for @typeOrSpeakExample.
  ///
  /// In en, this message translates to:
  /// **'Type or speak what to add. Example: two 32 ampere MCB Havells'**
  String get typeOrSpeakExample;

  /// No description provided for @typeOrSpeakWant.
  ///
  /// In en, this message translates to:
  /// **'Type or speak what you want to add'**
  String get typeOrSpeakWant;

  /// No description provided for @typeWhatYouWant.
  ///
  /// In en, this message translates to:
  /// **'Type what you want to add.'**
  String get typeWhatYouWant;

  /// No description provided for @listeningTapMic.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap the mic when you are done, then Search & add.'**
  String get listeningTapMic;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stopListening;

  /// No description provided for @voiceNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this device.'**
  String get voiceNotAvailable;

  /// No description provided for @couldNotProcessAi.
  ///
  /// In en, this message translates to:
  /// **'Could not process AI input.'**
  String get couldNotProcessAi;

  /// No description provided for @aiRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'AI request failed: {error}'**
  String aiRequestFailed(String error);

  /// No description provided for @addedItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Added {count} item(s).'**
  String addedItemsCount(int count);

  /// No description provided for @partnerOptional.
  ///
  /// In en, this message translates to:
  /// **'Partner (optional)'**
  String get partnerOptional;

  /// No description provided for @noAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'No address (optional)'**
  String get noAddressOptional;

  /// No description provided for @productsLimitedToShop.
  ///
  /// In en, this message translates to:
  /// **'Products are limited to the shop you selected.'**
  String get productsLimitedToShop;

  /// No description provided for @productSearchUsesShop.
  ///
  /// In en, this message translates to:
  /// **'Product search uses the shop you choose under Order details. Changing shop clears lines.'**
  String get productSearchUsesShop;

  /// No description provided for @linkedPartnersHelp.
  ///
  /// In en, this message translates to:
  /// **'Linked partners for this shop type (electrician, plumber, etc.).'**
  String get linkedPartnersHelp;

  /// No description provided for @createsPartnerAccount.
  ///
  /// In en, this message translates to:
  /// **'Creates an account with a reward-eligible type for this shop and attaches them.'**
  String get createsPartnerAccount;

  /// No description provided for @createsDeliveryAgent.
  ///
  /// In en, this message translates to:
  /// **'Creates a delivery agent account and attaches it to this shop.'**
  String get createsDeliveryAgent;

  /// No description provided for @partnerAddedLinked.
  ///
  /// In en, this message translates to:
  /// **'Partner added and linked to this shop.'**
  String get partnerAddedLinked;

  /// No description provided for @selectShopForPartner.
  ///
  /// In en, this message translates to:
  /// **'Select a shop for this partner.'**
  String get selectShopForPartner;

  /// No description provided for @noShopCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'No shop found for this account. Create a shop first.'**
  String get noShopCreateFirst;

  /// No description provided for @noShopCreateAdmin.
  ///
  /// In en, this message translates to:
  /// **'No shop found for this account. Create a shop in admin first.'**
  String get noShopCreateAdmin;

  /// No description provided for @noLinkedShop.
  ///
  /// In en, this message translates to:
  /// **'No linked shop found'**
  String get noLinkedShop;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProductTitle;

  /// No description provided for @createProduct.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get createProduct;

  /// No description provided for @productSaved.
  ///
  /// In en, this message translates to:
  /// **'Product saved successfully'**
  String get productSaved;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @productNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Product name is required'**
  String get productNameRequired;

  /// No description provided for @hindiName.
  ///
  /// In en, this message translates to:
  /// **'Hindi name'**
  String get hindiName;

  /// No description provided for @getHindiName.
  ///
  /// In en, this message translates to:
  /// **'Get Hindi name'**
  String get getHindiName;

  /// No description provided for @couldNotGetHindiName.
  ///
  /// In en, this message translates to:
  /// **'Could not get a Hindi name. Try again.'**
  String get couldNotGetHindiName;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @subCategory.
  ///
  /// In en, this message translates to:
  /// **'Sub Category'**
  String get subCategory;

  /// No description provided for @subcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get subcategory;

  /// No description provided for @parentCategory.
  ///
  /// In en, this message translates to:
  /// **'Parent category'**
  String get parentCategory;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Category is required'**
  String get categoryRequired;

  /// No description provided for @selectCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a category first.'**
  String get selectCategoryFirst;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @brandOptional.
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get brandOptional;

  /// No description provided for @brandNameIfNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Brand name (used if not selected)'**
  String get brandNameIfNotSelected;

  /// No description provided for @leaveEmptyIfBrandChosen.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you chose a brand from dropdown'**
  String get leaveEmptyIfBrandChosen;

  /// No description provided for @hsn.
  ///
  /// In en, this message translates to:
  /// **'HSN'**
  String get hsn;

  /// No description provided for @hsnCode.
  ///
  /// In en, this message translates to:
  /// **'HSN code'**
  String get hsnCode;

  /// No description provided for @skuRequired.
  ///
  /// In en, this message translates to:
  /// **'SKU *'**
  String get skuRequired;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @stockRequired.
  ///
  /// In en, this message translates to:
  /// **'Stock *'**
  String get stockRequired;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @uom.
  ///
  /// In en, this message translates to:
  /// **'UOM'**
  String get uom;

  /// No description provided for @uomShort.
  ///
  /// In en, this message translates to:
  /// **'Uom'**
  String get uomShort;

  /// No description provided for @pcs.
  ///
  /// In en, this message translates to:
  /// **'Pcs'**
  String get pcs;

  /// No description provided for @variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variant;

  /// No description provided for @variants.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get variants;

  /// No description provided for @variantRequired.
  ///
  /// In en, this message translates to:
  /// **'Variant *'**
  String get variantRequired;

  /// No description provided for @addVariant.
  ///
  /// In en, this message translates to:
  /// **'Add Variant'**
  String get addVariant;

  /// No description provided for @addAtLeastOneVariant.
  ///
  /// In en, this message translates to:
  /// **'Add at least one variant'**
  String get addAtLeastOneVariant;

  /// No description provided for @variantSkuRequired.
  ///
  /// In en, this message translates to:
  /// **'Variant SKU is required'**
  String get variantSkuRequired;

  /// No description provided for @variantNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Variant name (optional)'**
  String get variantNameOptional;

  /// No description provided for @variantOrSize.
  ///
  /// In en, this message translates to:
  /// **'Variant / size'**
  String get variantOrSize;

  /// No description provided for @noVariants.
  ///
  /// In en, this message translates to:
  /// **'No variants'**
  String get noVariants;

  /// No description provided for @noVariantsYet.
  ///
  /// In en, this message translates to:
  /// **'No variants yet.'**
  String get noVariantsYet;

  /// No description provided for @variantsActive.
  ///
  /// In en, this message translates to:
  /// **'Variants active'**
  String get variantsActive;

  /// No description provided for @activeVariantsHelp.
  ///
  /// In en, this message translates to:
  /// **'Active variants can be sold. You can turn a single size off on its row.'**
  String get activeVariantsHelp;

  /// No description provided for @attributes.
  ///
  /// In en, this message translates to:
  /// **'Attributes'**
  String get attributes;

  /// No description provided for @addAttribute.
  ///
  /// In en, this message translates to:
  /// **'Add attribute'**
  String get addAttribute;

  /// No description provided for @noAttributesAddBelow.
  ///
  /// In en, this message translates to:
  /// **'No attributes. Add one below.'**
  String get noAttributesAddBelow;

  /// No description provided for @labelOptional.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get labelOptional;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get key;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get images;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get addImage;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get chooseImage;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @takeAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takeAPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get choosePhoto;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @replaceImage.
  ///
  /// In en, this message translates to:
  /// **'Replace image'**
  String get replaceImage;

  /// No description provided for @generateImage.
  ///
  /// In en, this message translates to:
  /// **'Generate image'**
  String get generateImage;

  /// No description provided for @generating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generating;

  /// No description provided for @couldNotGenerateImage.
  ///
  /// In en, this message translates to:
  /// **'Could not generate an image. Try again.'**
  String get couldNotGenerateImage;

  /// No description provided for @generateImageHelp.
  ///
  /// In en, this message translates to:
  /// **'Generate uses the product name and brand. You can replace it with a real photo later.'**
  String get generateImageHelp;

  /// No description provided for @noImagesYet.
  ///
  /// In en, this message translates to:
  /// **'No images yet.'**
  String get noImagesYet;

  /// No description provided for @imageUploaded.
  ///
  /// In en, this message translates to:
  /// **'Image uploaded'**
  String get imageUploaded;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get uploadFailed;

  /// No description provided for @uploadImageEachRow.
  ///
  /// In en, this message translates to:
  /// **'Upload an image for each image row, or remove empty rows'**
  String get uploadImageEachRow;

  /// No description provided for @readyToUploadOnSave.
  ///
  /// In en, this message translates to:
  /// **'Ready to upload on save'**
  String get readyToUploadOnSave;

  /// No description provided for @productStatus.
  ///
  /// In en, this message translates to:
  /// **'Product status'**
  String get productStatus;

  /// No description provided for @productStatusForAll.
  ///
  /// In en, this message translates to:
  /// **'Product status for all'**
  String get productStatusForAll;

  /// No description provided for @publishedProductsHelp.
  ///
  /// In en, this message translates to:
  /// **'Published products appear in the store. You can change any product below.'**
  String get publishedProductsHelp;

  /// No description provided for @priceVisibleOnEshop.
  ///
  /// In en, this message translates to:
  /// **'Price visible at e-shop'**
  String get priceVisibleOnEshop;

  /// No description provided for @priceVisibleHelp.
  ///
  /// In en, this message translates to:
  /// **'When off, customers see “At the time of order” instead of the price.'**
  String get priceVisibleHelp;

  /// No description provided for @eshopPriceHidden.
  ///
  /// In en, this message translates to:
  /// **'E-shop price: hidden (At the time of order)'**
  String get eshopPriceHidden;

  /// No description provided for @eshopPriceVisible.
  ///
  /// In en, this message translates to:
  /// **'E-shop price: visible'**
  String get eshopPriceVisible;

  /// No description provided for @compareAtOptional.
  ///
  /// In en, this message translates to:
  /// **'Compare at (optional)'**
  String get compareAtOptional;

  /// No description provided for @sellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get sellingPrice;

  /// No description provided for @sellRate.
  ///
  /// In en, this message translates to:
  /// **'Sell Rate'**
  String get sellRate;

  /// No description provided for @purchaseRate.
  ///
  /// In en, this message translates to:
  /// **'Purchase Rate'**
  String get purchaseRate;

  /// No description provided for @lastPurchase.
  ///
  /// In en, this message translates to:
  /// **'Last purchase'**
  String get lastPurchase;

  /// No description provided for @lastPurchaseRate.
  ///
  /// In en, this message translates to:
  /// **'Last purchase rate'**
  String get lastPurchaseRate;

  /// No description provided for @netRate.
  ///
  /// In en, this message translates to:
  /// **'Net rate'**
  String get netRate;

  /// No description provided for @listPrice.
  ///
  /// In en, this message translates to:
  /// **'List price'**
  String get listPrice;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get discountPercent;

  /// No description provided for @marginPercent.
  ///
  /// In en, this message translates to:
  /// **'Margin %'**
  String get marginPercent;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @supplierOptional.
  ///
  /// In en, this message translates to:
  /// **'Supplier (optional)'**
  String get supplierOptional;

  /// No description provided for @supplierMargin.
  ///
  /// In en, this message translates to:
  /// **'Supplier margin'**
  String get supplierMargin;

  /// No description provided for @useSupplierDefault.
  ///
  /// In en, this message translates to:
  /// **'Use supplier default'**
  String get useSupplierDefault;

  /// No description provided for @itemCode.
  ///
  /// In en, this message translates to:
  /// **'Item code'**
  String get itemCode;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort order'**
  String get sortOrder;

  /// No description provided for @searchNameHindiBrand.
  ///
  /// In en, this message translates to:
  /// **'Search name, Hindi, brand, HSN, or SKU'**
  String get searchNameHindiBrand;

  /// No description provided for @allStock.
  ///
  /// In en, this message translates to:
  /// **'All stock'**
  String get allStock;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @recentlyAdded14.
  ///
  /// In en, this message translates to:
  /// **'Recently added (14 days)'**
  String get recentlyAdded14;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get newest;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @priceLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get priceLowToHigh;

  /// No description provided for @priceHighToLow.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get priceHighToLow;

  /// No description provided for @purchaseLow.
  ///
  /// In en, this message translates to:
  /// **'Purchase ↑'**
  String get purchaseLow;

  /// No description provided for @purchaseHigh.
  ///
  /// In en, this message translates to:
  /// **'Purchase ↓'**
  String get purchaseHigh;

  /// No description provided for @sellLow.
  ///
  /// In en, this message translates to:
  /// **'Sell ↑'**
  String get sellLow;

  /// No description provided for @sellHigh.
  ///
  /// In en, this message translates to:
  /// **'Sell ↓'**
  String get sellHigh;

  /// No description provided for @lowestPurchase.
  ///
  /// In en, this message translates to:
  /// **'Lowest purchase'**
  String get lowestPurchase;

  /// No description provided for @highestPurchase.
  ///
  /// In en, this message translates to:
  /// **'Highest purchase'**
  String get highestPurchase;

  /// No description provided for @lowestSell.
  ///
  /// In en, this message translates to:
  /// **'Lowest sell'**
  String get lowestSell;

  /// No description provided for @highestSell.
  ///
  /// In en, this message translates to:
  /// **'Highest sell'**
  String get highestSell;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searching;

  /// No description provided for @openProduct.
  ///
  /// In en, this message translates to:
  /// **'Open product'**
  String get openProduct;

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products : {count}'**
  String totalProducts(int count);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By: {label}'**
  String sortBy(String label);

  /// No description provided for @addShopToListProducts.
  ///
  /// In en, this message translates to:
  /// **'Add a shop to start listing products.'**
  String get addShopToListProducts;

  /// No description provided for @onlyOnShopsVisible.
  ///
  /// In en, this message translates to:
  /// **'Only products from shops set to On are visible on the dashboard.'**
  String get onlyOnShopsVisible;

  /// No description provided for @usedOnSalesInvoices.
  ///
  /// In en, this message translates to:
  /// **'Used on sales invoices. Same code for all sizes of this product.'**
  String get usedOnSalesInvoices;

  /// No description provided for @savedWithProductShown.
  ///
  /// In en, this message translates to:
  /// **'Saved with the product and shown next to the English name.'**
  String get savedWithProductShown;

  /// No description provided for @importInvoice.
  ///
  /// In en, this message translates to:
  /// **'Import invoice'**
  String get importInvoice;

  /// No description provided for @importFromInvoice.
  ///
  /// In en, this message translates to:
  /// **'Import from invoice'**
  String get importFromInvoice;

  /// No description provided for @choosePdfInvoice.
  ///
  /// In en, this message translates to:
  /// **'Choose PDF invoice'**
  String get choosePdfInvoice;

  /// No description provided for @chooseFileImageOrPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose file (image or PDF)'**
  String get chooseFileImageOrPdf;

  /// No description provided for @uploadInvoicePdfFirst.
  ///
  /// In en, this message translates to:
  /// **'Upload a purchase invoice PDF first.'**
  String get uploadInvoicePdfFirst;

  /// No description provided for @uploadInvoiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Upload a purchase invoice PDF. Matching sizes of the same item are grouped as one product with variants. Set selling prices, then create them together.'**
  String get uploadInvoiceHelp;

  /// No description provided for @extractProducts.
  ///
  /// In en, this message translates to:
  /// **'Extract products'**
  String get extractProducts;

  /// No description provided for @readingInvoice.
  ///
  /// In en, this message translates to:
  /// **'Reading invoice…'**
  String get readingInvoice;

  /// No description provided for @couldNotReadPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not read that PDF. Try another file.'**
  String get couldNotReadPdf;

  /// No description provided for @noProductsOnInvoice.
  ///
  /// In en, this message translates to:
  /// **'No products were found on this invoice.'**
  String get noProductsOnInvoice;

  /// No description provided for @invoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice details'**
  String get invoiceDetails;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @invoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice no.'**
  String get invoiceNo;

  /// No description provided for @invoiceDate.
  ///
  /// In en, this message translates to:
  /// **'Invoice date'**
  String get invoiceDate;

  /// No description provided for @invoiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Invoice description'**
  String get invoiceDescription;

  /// No description provided for @invoiceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invoice not found'**
  String get invoiceNotFound;

  /// No description provided for @correctAiMisread.
  ///
  /// In en, this message translates to:
  /// **'Correct anything the AI misread. These stay on the purchase record, not on the storefront product.'**
  String get correctAiMisread;

  /// No description provided for @supplierName.
  ///
  /// In en, this message translates to:
  /// **'Supplier name'**
  String get supplierName;

  /// No description provided for @supplierGstin.
  ///
  /// In en, this message translates to:
  /// **'Supplier GSTIN'**
  String get supplierGstin;

  /// No description provided for @gstin.
  ///
  /// In en, this message translates to:
  /// **'GSTIN'**
  String get gstin;

  /// No description provided for @gstinOptional.
  ///
  /// In en, this message translates to:
  /// **'GSTIN (optional)'**
  String get gstinOptional;

  /// No description provided for @nameOrGstin.
  ///
  /// In en, this message translates to:
  /// **'Name or GSTIN'**
  String get nameOrGstin;

  /// No description provided for @selectCategoryForNew.
  ///
  /// In en, this message translates to:
  /// **'Select a category for the new products.'**
  String get selectCategoryForNew;

  /// No description provided for @selectAtLeastOneProduct.
  ///
  /// In en, this message translates to:
  /// **'Select at least one product to create.'**
  String get selectAtLeastOneProduct;

  /// No description provided for @skipThisItem.
  ///
  /// In en, this message translates to:
  /// **'Skip this item'**
  String get skipThisItem;

  /// No description provided for @alreadyImported.
  ///
  /// In en, this message translates to:
  /// **'Already imported: {name}'**
  String alreadyImported(String name);

  /// No description provided for @alreadyImportedItemCode.
  ///
  /// In en, this message translates to:
  /// **'Already imported (item code): {name}'**
  String alreadyImportedItemCode(String name);

  /// No description provided for @alreadyInCatalog.
  ///
  /// In en, this message translates to:
  /// **'Already in catalog: {name}'**
  String alreadyInCatalog(String name);

  /// No description provided for @looksSimilarTo.
  ///
  /// In en, this message translates to:
  /// **'Looks similar to: {name}'**
  String looksSimilarTo(String name);

  /// No description provided for @createdProducts.
  ///
  /// In en, this message translates to:
  /// **'Created {count} products.'**
  String createdProducts(int count);

  /// No description provided for @createdSkipped.
  ///
  /// In en, this message translates to:
  /// **'Created {created} products. Skipped {skipped} duplicates.'**
  String createdSkipped(int created, int skipped);

  /// No description provided for @createProductsCount.
  ///
  /// In en, this message translates to:
  /// **'Create {count} products'**
  String createProductsCount(int count);

  /// No description provided for @invoiceRowsGrouped.
  ///
  /// In en, this message translates to:
  /// **'{rows} invoice rows, grouped into {products} products'**
  String invoiceRowsGrouped(int rows, int products);

  /// No description provided for @supplierItemCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Supplier item code from the invoice. Used to skip duplicates on later uploads.'**
  String get supplierItemCodeHelp;

  /// No description provided for @usedWithInvoiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Used with the invoice description to skip duplicates.'**
  String get usedWithInvoiceDescription;

  /// No description provided for @lineNumber.
  ///
  /// In en, this message translates to:
  /// **'Line {n}'**
  String lineNumber(int n);

  /// No description provided for @lineItems.
  ///
  /// In en, this message translates to:
  /// **'Line items'**
  String get lineItems;

  /// No description provided for @noLineItems.
  ///
  /// In en, this message translates to:
  /// **'No line items'**
  String get noLineItems;

  /// No description provided for @afterDiscountAndGst.
  ///
  /// In en, this message translates to:
  /// **'After discount and GST'**
  String get afterDiscountAndGst;

  /// No description provided for @cgst.
  ///
  /// In en, this message translates to:
  /// **'CGST'**
  String get cgst;

  /// No description provided for @sgst.
  ///
  /// In en, this message translates to:
  /// **'SGST'**
  String get sgst;

  /// No description provided for @igst.
  ///
  /// In en, this message translates to:
  /// **'IGST'**
  String get igst;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @purchaseNumber.
  ///
  /// In en, this message translates to:
  /// **'Purchase #{id}'**
  String purchaseNumber(String id);

  /// No description provided for @noPurchaseInvoicesYet.
  ///
  /// In en, this message translates to:
  /// **'No purchase invoices yet'**
  String get noPurchaseInvoicesYet;

  /// No description provided for @itemsCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCountShort(int count);

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get addSupplier;

  /// No description provided for @saveSupplier.
  ///
  /// In en, this message translates to:
  /// **'Save supplier'**
  String get saveSupplier;

  /// No description provided for @supplierSaved.
  ///
  /// In en, this message translates to:
  /// **'Supplier saved.'**
  String get supplierSaved;

  /// No description provided for @noSuppliersYet.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet'**
  String get noSuppliersYet;

  /// No description provided for @searchSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Search suppliers'**
  String get searchSuppliers;

  /// No description provided for @suppliersHelp.
  ///
  /// In en, this message translates to:
  /// **'Suppliers are created automatically when you import an invoice. You can also add one here and set a default margin for all of their products.'**
  String get suppliersHelp;

  /// No description provided for @usedToMatchSupplier.
  ///
  /// In en, this message translates to:
  /// **'Used to match this supplier on the next invoice upload.'**
  String get usedToMatchSupplier;

  /// No description provided for @defaultMarginPercent.
  ///
  /// In en, this message translates to:
  /// **'Default margin %'**
  String get defaultMarginPercent;

  /// No description provided for @marginForAllProducts.
  ///
  /// In en, this message translates to:
  /// **'Margin % for all products'**
  String get marginForAllProducts;

  /// No description provided for @applyMarginToAllQ.
  ///
  /// In en, this message translates to:
  /// **'Apply margin to all products?'**
  String get applyMarginToAllQ;

  /// No description provided for @applyMarginToSelling.
  ///
  /// In en, this message translates to:
  /// **'Apply margin to selling prices'**
  String get applyMarginToSelling;

  /// No description provided for @applyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply to all'**
  String get applyToAll;

  /// No description provided for @saveDefault.
  ///
  /// In en, this message translates to:
  /// **'Save default'**
  String get saveDefault;

  /// No description provided for @supplierMarginSaved.
  ///
  /// In en, this message translates to:
  /// **'Supplier margin saved.'**
  String get supplierMarginSaved;

  /// No description provided for @savedForSupplierHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved for this supplier. Apply to all of their products below, or change one product at a time in Manage Products.'**
  String get savedForSupplierHelp;

  /// No description provided for @savedOnProductHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved on this product. Apply to selling prices from last purchase rate, or change all products of this supplier from Suppliers & margins.'**
  String get savedOnProductHelp;

  /// No description provided for @supplierHasNoProducts.
  ///
  /// In en, this message translates to:
  /// **'This supplier has no products yet. Save {margin}% as the default for future products?'**
  String supplierHasNoProducts(String margin);

  /// No description provided for @setAllProducts.
  ///
  /// In en, this message translates to:
  /// **'Set all {count} product{plural}'**
  String setAllProducts(int count, String plural);

  /// No description provided for @updatedProducts.
  ///
  /// In en, this message translates to:
  /// **'Updated {count} product{plural}'**
  String updatedProducts(int count, String plural);

  /// No description provided for @applyMarginPercent.
  ///
  /// In en, this message translates to:
  /// **'Apply {margin}% to all'**
  String applyMarginPercent(String margin);

  /// No description provided for @marginLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin {label}'**
  String marginLabel(String label);

  /// No description provided for @addShop.
  ///
  /// In en, this message translates to:
  /// **'Add shop'**
  String get addShop;

  /// No description provided for @createShop.
  ///
  /// In en, this message translates to:
  /// **'Create shop'**
  String get createShop;

  /// No description provided for @createShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Shop'**
  String get createShopTitle;

  /// No description provided for @editShop.
  ///
  /// In en, this message translates to:
  /// **'Edit Shop'**
  String get editShop;

  /// No description provided for @shopCreated.
  ///
  /// In en, this message translates to:
  /// **'Shop created'**
  String get shopCreated;

  /// No description provided for @shopUpdated.
  ///
  /// In en, this message translates to:
  /// **'Shop updated'**
  String get shopUpdated;

  /// No description provided for @noShopsYet.
  ///
  /// In en, this message translates to:
  /// **'No shops yet'**
  String get noShopsYet;

  /// No description provided for @youHaveNoShops.
  ///
  /// In en, this message translates to:
  /// **'You have no shops yet.'**
  String get youHaveNoShops;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// No description provided for @shopType.
  ///
  /// In en, this message translates to:
  /// **'Shop type'**
  String get shopType;

  /// No description provided for @pleaseSelectShopType.
  ///
  /// In en, this message translates to:
  /// **'Please select a shop type.'**
  String get pleaseSelectShopType;

  /// No description provided for @shopTypeCannotChange.
  ///
  /// In en, this message translates to:
  /// **'Shop type cannot be changed after it is set.'**
  String get shopTypeCannotChange;

  /// No description provided for @onceShopTypeSelected.
  ///
  /// In en, this message translates to:
  /// **'Once a shop type is selected, it cannot be changed.'**
  String get onceShopTypeSelected;

  /// No description provided for @noShopTypesAskAdmin.
  ///
  /// In en, this message translates to:
  /// **'No shop types are available. Ask an admin to add one first.'**
  String get noShopTypesAskAdmin;

  /// No description provided for @shopIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop is required'**
  String get shopIsRequired;

  /// No description provided for @shopIsOn.
  ///
  /// In en, this message translates to:
  /// **'Shop is On'**
  String get shopIsOn;

  /// No description provided for @contactNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Contact name *'**
  String get contactNameRequired;

  /// No description provided for @alternateNumber.
  ///
  /// In en, this message translates to:
  /// **'Alternate number'**
  String get alternateNumber;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @shopFrontPhoto.
  ///
  /// In en, this message translates to:
  /// **'Shop front photo'**
  String get shopFrontPhoto;

  /// No description provided for @ownerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Owner photo'**
  String get ownerPhoto;

  /// No description provided for @photosAndDocuments.
  ///
  /// In en, this message translates to:
  /// **'Photos & documents'**
  String get photosAndDocuments;

  /// No description provided for @uploadShopDocsHelp.
  ///
  /// In en, this message translates to:
  /// **'Upload a front photo, owner photo, and shop documents. Images or PDFs are accepted for certificates.'**
  String get uploadShopDocsHelp;

  /// No description provided for @aadharCard.
  ///
  /// In en, this message translates to:
  /// **'Aadhar Card'**
  String get aadharCard;

  /// No description provided for @gstCertificate.
  ///
  /// In en, this message translates to:
  /// **'GST Certificate'**
  String get gstCertificate;

  /// No description provided for @electricityBill.
  ///
  /// In en, this message translates to:
  /// **'Electricity Bill'**
  String get electricityBill;

  /// No description provided for @shopLicense.
  ///
  /// In en, this message translates to:
  /// **'Shop License'**
  String get shopLicense;

  /// No description provided for @notUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded'**
  String get notUploaded;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @attach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attach;

  /// No description provided for @attachPartner.
  ///
  /// In en, this message translates to:
  /// **'Attach partner'**
  String get attachPartner;

  /// No description provided for @detach.
  ///
  /// In en, this message translates to:
  /// **'Detach'**
  String get detach;

  /// No description provided for @detachPartner.
  ///
  /// In en, this message translates to:
  /// **'Detach partner'**
  String get detachPartner;

  /// No description provided for @attachedShops.
  ///
  /// In en, this message translates to:
  /// **'Attached shops'**
  String get attachedShops;

  /// No description provided for @noPartnersAttached.
  ///
  /// In en, this message translates to:
  /// **'No partners attached yet.'**
  String get noPartnersAttached;

  /// No description provided for @noMatchingPartners.
  ///
  /// In en, this message translates to:
  /// **'No matching partners found.'**
  String get noMatchingPartners;

  /// No description provided for @partnersAttachHelp.
  ///
  /// In en, this message translates to:
  /// **'Partners attached here can be selected on orders and earn reward points.'**
  String get partnersAttachHelp;

  /// No description provided for @saveShopFirstPartners.
  ///
  /// In en, this message translates to:
  /// **'Save the shop first, then you can attach electricians, plumbers, or other reward-eligible partners.'**
  String get saveShopFirstPartners;

  /// No description provided for @removePartnerFromShop.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this shop? Their account stays active.'**
  String removePartnerFromShop(String name);

  /// No description provided for @couldNotLoadPartners.
  ///
  /// In en, this message translates to:
  /// **'Could not load partners: {error}'**
  String couldNotLoadPartners(String error);

  /// No description provided for @pickFileFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick a file from your gallery'**
  String get pickFileFromGallery;

  /// No description provided for @addMeeting.
  ///
  /// In en, this message translates to:
  /// **'Add meeting'**
  String get addMeeting;

  /// No description provided for @newMeeting.
  ///
  /// In en, this message translates to:
  /// **'New meeting'**
  String get newMeeting;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meeting;

  /// No description provided for @saveMeeting.
  ///
  /// In en, this message translates to:
  /// **'Save meeting'**
  String get saveMeeting;

  /// No description provided for @meetingSavedSms.
  ///
  /// In en, this message translates to:
  /// **'Meeting saved. SMS sent to partners.'**
  String get meetingSavedSms;

  /// No description provided for @noMeetingsYet.
  ///
  /// In en, this message translates to:
  /// **'No meetings yet'**
  String get noMeetingsYet;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get titleRequired;

  /// No description provided for @detailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Details *'**
  String get detailsRequired;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get selectTime;

  /// No description provided for @selectDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Select date and time.'**
  String get selectDateAndTime;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet.'**
  String get noPhotosYet;

  /// No description provided for @photosUploaded.
  ///
  /// In en, this message translates to:
  /// **'Photos uploaded.'**
  String get photosUploaded;

  /// No description provided for @locationColon.
  ///
  /// In en, this message translates to:
  /// **'Location: {location}'**
  String locationColon(String location);

  /// No description provided for @shopColon.
  ///
  /// In en, this message translates to:
  /// **'Shop: {name}'**
  String shopColon(String name);

  /// No description provided for @india.
  ///
  /// In en, this message translates to:
  /// **'India'**
  String get india;

  /// No description provided for @electrician.
  ///
  /// In en, this message translates to:
  /// **'Electrician'**
  String get electrician;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primary;

  /// No description provided for @notPrimary.
  ///
  /// In en, this message translates to:
  /// **'Not primary'**
  String get notPrimary;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @previousSize.
  ///
  /// In en, this message translates to:
  /// **'Previous size'**
  String get previousSize;

  /// No description provided for @filtered.
  ///
  /// In en, this message translates to:
  /// **'Filtered'**
  String get filtered;

  /// No description provided for @sms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get sms;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @optionNumber.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String optionNumber(int n);

  /// No description provided for @variantNumber.
  ///
  /// In en, this message translates to:
  /// **'Variant {n}'**
  String variantNumber(int n);

  /// No description provided for @imageNumber.
  ///
  /// In en, this message translates to:
  /// **'Image {n}'**
  String imageNumber(int n);

  /// No description provided for @brandColon.
  ///
  /// In en, this message translates to:
  /// **'Brand: {name}'**
  String brandColon(String name);

  /// No description provided for @categoryColon.
  ///
  /// In en, this message translates to:
  /// **'Category: {name}'**
  String categoryColon(String name);

  /// No description provided for @supplierColon.
  ///
  /// In en, this message translates to:
  /// **'Supplier: {name}'**
  String supplierColon(String name);

  /// No description provided for @hsnColon.
  ///
  /// In en, this message translates to:
  /// **'HSN: {code}'**
  String hsnColon(String code);

  /// No description provided for @skuColon.
  ///
  /// In en, this message translates to:
  /// **'SKU: {sku}'**
  String skuColon(String sku);

  /// No description provided for @stockColon.
  ///
  /// In en, this message translates to:
  /// **'Stock: {stock}'**
  String stockColon(String stock);

  /// No description provided for @priceColon.
  ///
  /// In en, this message translates to:
  /// **'Price: ₹{price}'**
  String priceColon(String price);

  /// No description provided for @compareAtColon.
  ///
  /// In en, this message translates to:
  /// **'Compare at: ₹{price}'**
  String compareAtColon(String price);

  /// No description provided for @lastPurchaseColon.
  ///
  /// In en, this message translates to:
  /// **'Last purchase {amount}'**
  String lastPurchaseColon(String amount);

  /// No description provided for @lastPurchaseRateColon.
  ///
  /// In en, this message translates to:
  /// **'Last purchase rate: ₹{price}'**
  String lastPurchaseRateColon(String price);

  /// No description provided for @attributesColon.
  ///
  /// In en, this message translates to:
  /// **'Attributes: {text}'**
  String attributesColon(String text);

  /// No description provided for @statusColon.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusColon(String status);

  /// No description provided for @reasonColon.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String reasonColon(String reason);

  /// No description provided for @mobileColon.
  ///
  /// In en, this message translates to:
  /// **'Mobile: {phone}'**
  String mobileColon(String phone);

  /// No description provided for @slugColon.
  ///
  /// In en, this message translates to:
  /// **'Slug: {slug}'**
  String slugColon(String slug);

  /// No description provided for @qtyStock.
  ///
  /// In en, this message translates to:
  /// **'Qty {qty}'**
  String qtyStock(String qty);

  /// No description provided for @qtyVariant.
  ///
  /// In en, this message translates to:
  /// **'Qty {qty} • {variant}'**
  String qtyVariant(String qty, String variant);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get saveFailed;

  /// No description provided for @saveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String saveFailedError(String error);

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed: {error}'**
  String updateFailed(String error);

  /// No description provided for @uploadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String uploadFailedError(String error);

  /// No description provided for @thisCustomer.
  ///
  /// In en, this message translates to:
  /// **'this customer'**
  String get thisCustomer;

  /// No description provided for @noCustomerAccountLinked.
  ///
  /// In en, this message translates to:
  /// **'No customer account linked.'**
  String get noCustomerAccountLinked;

  /// No description provided for @rsPrefix.
  ///
  /// In en, this message translates to:
  /// **'Rs '**
  String get rsPrefix;

  /// No description provided for @purchaseRateWithRs.
  ///
  /// In en, this message translates to:
  /// **'Purchase Rate\n(₹)'**
  String get purchaseRateWithRs;

  /// No description provided for @sellRateWithRs.
  ///
  /// In en, this message translates to:
  /// **'Sell Rate\n(₹)'**
  String get sellRateWithRs;

  /// No description provided for @outOfStockCaps.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStockCaps;

  /// No description provided for @loginCaps.
  ///
  /// In en, this message translates to:
  /// **'LOGIN'**
  String get loginCaps;

  /// No description provided for @nameEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Name, email, or phone…'**
  String get nameEmailOrPhone;

  /// No description provided for @localappCaps.
  ///
  /// In en, this message translates to:
  /// **'LOCALAPP'**
  String get localappCaps;

  /// No description provided for @enterValid10DigitNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit number'**
  String get enterValid10DigitNumber;

  /// No description provided for @enter10DigitMobileShort.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile'**
  String get enter10DigitMobileShort;

  /// No description provided for @searchCustomerNameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Search by customer name or phone'**
  String get searchCustomerNameOrPhone;

  /// No description provided for @saleAmount.
  ///
  /// In en, this message translates to:
  /// **'Sale {amount}'**
  String saleAmount(String amount);

  /// No description provided for @productsCountSimple.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String productsCountSimple(int count);

  /// No description provided for @shopPartnerOptional.
  ///
  /// In en, this message translates to:
  /// **'{shop} — partner (optional)'**
  String shopPartnerOptional(String shop);

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photo{plural}'**
  String photosCount(int count, String plural);

  /// No description provided for @notFoundList.
  ///
  /// In en, this message translates to:
  /// **' Not found: {names}'**
  String notFoundList(String names);

  /// No description provided for @variantPriceStock.
  ///
  /// In en, this message translates to:
  /// **'{label} — ₹{price} (stock {stock})'**
  String variantPriceStock(String label, String price, String stock);

  /// No description provided for @variantColonPrice.
  ///
  /// In en, this message translates to:
  /// **'Variant: {label} — ₹{price}'**
  String variantColonPrice(String label, String price);

  /// No description provided for @ptsMinusType.
  ///
  /// In en, this message translates to:
  /// **'-{points} pts · {type}'**
  String ptsMinusType(String points, String type);

  /// No description provided for @ptsPlusSource.
  ///
  /// In en, this message translates to:
  /// **'+{points} pts · {source}'**
  String ptsPlusSource(String points, String source);

  /// No description provided for @ptsPlus.
  ///
  /// In en, this message translates to:
  /// **'+{points} pts'**
  String ptsPlus(String points);

  /// No description provided for @itemCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} item{plural}'**
  String itemCountLabel(int count, String plural);

  /// No description provided for @productsSelectedOf.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} products selected'**
  String productsSelectedOf(int selected, int total);

  /// No description provided for @variantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} variants'**
  String variantsCount(int count);

  /// No description provided for @labelInactive.
  ///
  /// In en, this message translates to:
  /// **'{label} · Inactive'**
  String labelInactive(String label);

  /// No description provided for @partnerAttached.
  ///
  /// In en, this message translates to:
  /// **'{name} attached'**
  String partnerAttached(String name);

  /// No description provided for @ptsCount.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String ptsCount(String points);

  /// No description provided for @sentFailedSkippedDot.
  ///
  /// In en, this message translates to:
  /// **'Sent {sent} · Failed {failed} · Skipped {skipped}'**
  String sentFailedSkippedDot(int sent, int failed, int skipped);

  /// No description provided for @marginInvoiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved on each product and as this supplier’s default. Selling price = net rate + this margin, rounded to the nearest rupee. Change later per product, or for all products of this supplier.'**
  String get marginInvoiceHelp;

  /// No description provided for @netRateInvoiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Net rate starts as list price after discount. CGST and SGST are added on top. If IGST is filled, only IGST is added. Each row’s tax amount is that rate times the quantity.'**
  String get netRateInvoiceHelp;

  /// No description provided for @existingProduct.
  ///
  /// In en, this message translates to:
  /// **'existing product'**
  String get existingProduct;

  /// No description provided for @anExistingProduct.
  ///
  /// In en, this message translates to:
  /// **'an existing product'**
  String get anExistingProduct;

  /// No description provided for @setAllSupplierProducts.
  ///
  /// In en, this message translates to:
  /// **'Set all {count} product{plural} of this supplier to {margin}% margin and recalculate selling prices from last purchase rate.'**
  String setAllSupplierProducts(int count, String plural, String margin);

  /// No description provided for @updatedSellingPrices.
  ///
  /// In en, this message translates to:
  /// **'Updated {products} product{productPlural} ({variants} selling price{pricePlural}).'**
  String updatedSellingPrices(
    int products,
    String productPlural,
    int variants,
    String pricePlural,
  );

  /// No description provided for @orderOb.
  ///
  /// In en, this message translates to:
  /// **'Order #OB{id}'**
  String orderOb(String id);

  /// No description provided for @invoiceNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String invoiceNumberTitle(String number);

  /// No description provided for @partnerStar.
  ///
  /// In en, this message translates to:
  /// **'Partner *'**
  String get partnerStar;

  /// No description provided for @sendDuesReminderPending.
  ///
  /// In en, this message translates to:
  /// **'Send a dues reminder to {count} customer{plural} with pending dues?'**
  String sendDuesReminderPending(int count, String plural);

  /// No description provided for @marginColon.
  ///
  /// In en, this message translates to:
  /// **'Margin: {value}%'**
  String marginColon(String value);

  /// No description provided for @applyMarginAllProducts.
  ///
  /// In en, this message translates to:
  /// **'Apply {margin}% to all {count} products'**
  String applyMarginAllProducts(String margin, int count);

  /// No description provided for @noHindiNameReturned.
  ///
  /// In en, this message translates to:
  /// **'No Hindi name returned'**
  String get noHindiNameReturned;

  /// No description provided for @invalidUploadResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid upload response'**
  String get invalidUploadResponse;

  /// No description provided for @noImageReturned.
  ///
  /// In en, this message translates to:
  /// **'No image returned'**
  String get noImageReturned;

  /// No description provided for @invalidCreateCustomerResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create customer response'**
  String get invalidCreateCustomerResponse;

  /// No description provided for @invalidCreatePartnerResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create partner response'**
  String get invalidCreatePartnerResponse;

  /// No description provided for @invalidCreateDeliveryAgentResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create delivery agent response'**
  String get invalidCreateDeliveryAgentResponse;

  /// No description provided for @invalidCreateAddressResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create address response'**
  String get invalidCreateAddressResponse;

  /// No description provided for @invalidCreateOrderResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create order response'**
  String get invalidCreateOrderResponse;

  /// No description provided for @invalidCreateOfflineBillResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create offline bill response'**
  String get invalidCreateOfflineBillResponse;

  /// No description provided for @invalidUpdateOfflineBillResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid update offline bill response'**
  String get invalidUpdateOfflineBillResponse;

  /// No description provided for @invalidCreateMeetingResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid create meeting response'**
  String get invalidCreateMeetingResponse;

  /// No description provided for @invalidUploadMeetingPhotosResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid upload meeting photos response'**
  String get invalidUploadMeetingPhotosResponse;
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
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
