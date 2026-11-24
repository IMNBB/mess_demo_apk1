import 'package:mess_demo_apk1/core/localization/app_language.dart';

class AppLocalizations {
  const AppLocalizations(this.language);

  final AppLanguage language;

  String text(String key) {
    return _values[language.code]?[key] ?? _values['en']?[key] ?? key;
  }

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'welcome.title': 'Welcome to Messwala',
      'welcome.subtitle':
          'Manage your mess meals, members, and payments in one simple app.',
      'welcome.signIn': 'Sign in',
      'welcome.signUp': 'Create account',
      'welcome.language': 'Language',
      'auth.signInTitle': 'Sign in',
      'auth.signInSubtitle': 'Enter your details to continue.',
      'auth.signUpTitle': 'Create account',
      'auth.signUpSubtitle': 'Add your basic details to start.',
      'auth.firstName': 'First name',
      'auth.lastName': 'Last name',
      'auth.email': 'Email address',
      'auth.password': 'Password',
      'auth.accountTypeTitle': 'I want to use Messwala as',
      'auth.customerAccountTitle': 'Customer',
      'auth.customerAccountSubtitle': 'Join a mess and manage your meals.',
      'auth.ownerAccountTitle': 'Mess owner',
      'auth.ownerAccountSubtitle': 'Register your mess for verification.',
      'auth.signInButton': 'Sign in',
      'auth.signUpButton': 'Create account',
      'auth.noAccount': 'New user?',
      'auth.hasAccount': 'Already have an account?',
      'auth.goToSignUp': 'Create account',
      'auth.goToSignIn': 'Sign in',
      'auth.signOut': 'Sign out',
      'auth.serverUnreachable':
          'Cannot reach the server. Check your connection and try again.',
      'auth.sessionExpired': 'Your session expired. Please sign in again.',
      'auth.signedOut': 'You have been signed out.',
      'auth.emailExists': 'An account with this email already exists.',
      'validation.firstNameRequired': 'Please enter your first name.',
      'validation.lastNameRequired': 'Please enter your last name.',
      'validation.nameInvalid': 'Name can use letters and spaces only.',
      'validation.nameShort': 'Name must be at least 2 letters.',
      'validation.accountNameInvalid':
          'Use letters, spaces, hyphens, apostrophes and dots only, starting with a letter.',
      'validation.accountNameLong': 'Name can be at most 100 characters.',
      'validation.emailRequired': 'Please enter your email address.',
      'validation.emailInvalid': 'Please enter a valid email address.',
      'validation.passwordRequired': 'Please enter your password.',
      'validation.passwordShort': 'Password must be 8 to 20 characters.',
      'validation.passwordWeak':
          'Password needs a letter, a number, an uppercase letter and a special character (like ! @ #).',
      'business.title': 'What do you want to do?',
      'business.subtitle':
          'Choose one option. You can change or add more later.',
      'business.joinTitle': 'Join a mess',
      'business.joinSubtitle':
          'For students or customers who want meal service.',
      'business.addTitle': 'Add a mess',
      'business.addSubtitle':
          'For owners who want to register and manage a mess.',
      'common.continue': 'Continue',
      'common.back': 'Back',
      'common.retry': 'Try again',
      'addMess.title': 'Add a mess',
      'addMess.subtitle':
          'We will collect mess details, timings, packages, and owner information in this flow.',
      'addMess.form.title': 'Add your mess',
      'addMess.form.subtitle':
          'Fill these steps carefully. Your mess will go for verification after review.',
      'addMess.basic.title': 'Basic mess details',
      'addMess.basic.subtitle':
          'Tell us the name, address, and contact details.',
      'addMess.basic.messName': 'Mess name',
      'addMess.basic.phone': 'Mobile number',
      'addMess.basic.address': 'Full address',
      'addMess.basic.city': 'City or area',
      'addMess.basic.pincode': 'Pincode',
      'addMess.basic.description': 'Short description',
      'addMess.options.title': 'Food and service',
      'addMess.options.subtitle':
          'Select only the services your mess provides.',
      'addMess.options.meals': 'Meals provided',
      'addMess.options.foodType': 'Food type',
      'addMess.options.serviceType': 'Serving type',
      'addMess.timings.title': 'Meal timings',
      'addMess.timings.subtitle':
          'Set start and end time only for selected meals.',
      'addMess.timings.startTime': 'Start',
      'addMess.timings.endTime': 'End',
      'addMess.timings.selectTime': 'Select',
      'addMess.timings.closedDaysTitle': 'Mess closed days',
      'addMess.timings.closedDaysSubtitle':
          'Select the days when this meal will not be served.',
      'addMess.packages.title': 'Package setup',
      'addMess.packages.subtitle':
          'Choose monthly or flexible package for each selected meal.',
      'addMess.packages.monthly': 'Monthly',
      'addMess.packages.flexible': 'Flexible',
      'addMess.packages.monthlyPackage': 'Monthly package',
      'addMess.packages.flexiblePackage': 'Flexible package',
      'addMess.packages.monthlyCoins': 'Monthly meal coins',
      'addMess.packages.carryForward': 'Allow carry forward?',
      'addMess.packages.carryForwardLimit': 'Carry forward limit',
      'addMess.packages.extendable': 'Allow extra days?',
      'addMess.packages.extendedDays': 'Extra days',
      'addMess.review.title': 'Review details',
      'addMess.review.subtitle':
          'Check all details before sending for verification.',
      'addMess.review.submit': 'Send for verification',
      'addMess.review.noOffDay': 'No off day',
      'addMess.defaultCoins.title': 'Use default coins?',
      'addMess.defaultCoins.message':
          'Some monthly coins are still set to 30. Do you want to continue with this default value?',
      'addMess.defaultCoins.edit': 'Edit',
      'addMess.defaultCoins.use': 'Use default',
      'addMess.validation.messNameRequired': 'Please enter mess name.',
      'addMess.validation.messNameShort':
          'Mess name must be at least 3 characters.',
      'addMess.validation.phoneRequired': 'Please enter mobile number.',
      'addMess.validation.phoneInvalid':
          'Enter 10 digits starting with 6, 7, 8 or 9, with no spaces.',
      'addMess.validation.addressRequired': 'Please enter full address.',
      'addMess.validation.cityRequired': 'Please enter city or area.',
      'addMess.validation.cityInvalid':
          'City can use letters, numbers, spaces, and hyphen only.',
      'addMess.validation.pincodeRequired': 'Please enter pincode.',
      'addMess.validation.pincodeInvalid':
          'Pincode must be 6 digits and cannot start with 0.',
      'addMess.validation.descriptionRequired':
          'Please enter a short description.',
      'addMess.validation.mealRequired': 'Select at least one meal.',
      'addMess.validation.foodTypeRequired': 'Select at least one food type.',
      'addMess.validation.serviceTypeRequired':
          'Select at least one serving type.',
      'addMess.validation.timingRequired':
          'Set start and end time for every selected meal.',
      'addMess.validation.timingInvalid':
          'Start and end time must be different.',
      'addMess.validation.offDaysInvalid':
          'A meal cannot be closed on all 7 days.',
      'addMess.validation.packageRequired':
          'Select monthly or flexible package for at least one meal.',
      'addMess.validation.monthlyCoinsRequired':
          'Monthly meal coins must be greater than 0.',
      'addMess.validation.carryForwardRequired':
          'Carry forward limit must be greater than 0.',
      'addMess.validation.carryForwardTooHigh':
          'Carry forward limit cannot be greater than monthly coins.',
      'addMess.validation.extendedDaysRequired':
          'Extra days must be greater than 0.',
      'meal.breakfast': 'Breakfast',
      'meal.lunch': 'Lunch',
      'meal.dinner': 'Dinner',
      'food.veg': 'Veg',
      'food.nonVeg': 'Non-Veg',
      'service.dineIn': 'Dine-in',
      'service.delivery': 'Delivery',
      'day.monday': 'Monday',
      'day.tuesday': 'Tuesday',
      'day.wednesday': 'Wednesday',
      'day.thursday': 'Thursday',
      'day.friday': 'Friday',
      'day.saturday': 'Saturday',
      'day.sunday': 'Sunday',
      // Edit mess screen (English only).
      'editMess.title': 'Edit mess',
      'editMess.editMess': 'Edit mess',
      'editMess.editDetails': 'Edit details',
      'editMess.save': 'Save',
      'editMess.saving': 'Saving...',
      'editMess.saved': 'Saved.',
      'editMess.noChanges': 'No changes to save.',
      'editMess.fixedTitle': 'Offered by your mess',
      'editMess.fixedNote': 'To change these, contact support.',
      'editMess.monthly': 'Monthly packages',
      'editMess.unavailable': 'This package type is not available right now.',
      'customerForm.title': 'Tell us about you',
      'customerForm.subtitle':
          'Complete this once before searching or joining any mess.',
      'customerForm.phone': 'Mobile number',
      'customerForm.hometown': 'Hometown',
      'customerForm.favouriteDish': 'Favourite dish',
      'customerForm.birthDate': 'Birth date',
      'customerForm.birthDatePickerTitle': 'Select birth date',
      'customerForm.submit': 'Continue to search mess',
      'customerForm.save': 'Save',
      'customerForm.editProfile': 'Edit profile',
      'customerForm.noChanges': 'No changes to save.',
      'customerForm.birthDateFuture': 'Birth date must be before today.',
      'customerForm.validation.phoneRequired': 'Please enter mobile number.',
      'customerForm.validation.phoneInvalid':
          'Enter a valid 10 digit mobile number starting with 6, 7, 8, or 9.',
      'customerForm.validation.hometownRequired': 'Please enter your hometown.',
      'customerForm.validation.favouriteDishRequired':
          'Please enter your favourite dish.',
      'customerForm.validation.birthDateRequired':
          'Please select your birth date.',
      'customerForm.validation.safeTextInvalid':
          'Use letters and spaces only (up to 100 characters).',
      'joinMess.title': 'Join a mess',
      'joinMess.subtitle':
          'You will be able to search a mess or join using a mess code in this flow.',
      'joinMess.searchLabel': 'Search mess',
      'joinMess.searchHint': 'Enter mess name or area',
      'joinMess.clearSearch': 'Clear search',
      'joinMess.filtersTitle': 'Filters',
      'joinMess.foodType': 'Food type',
      'joinMess.packageType': 'Package type',
    },
    'hi': {
      'welcome.title': 'मेसवाला में आपका स्वागत है',
      'welcome.subtitle':
          'अपने मेस के भोजन, सदस्यों और भुगतान को एक आसान ऐप में संभालें।',
      'welcome.signIn': 'साइन इन',
      'welcome.signUp': 'खाता बनाएं',
      'welcome.language': 'भाषा',
      'auth.signInTitle': 'साइन इन',
      'auth.signInSubtitle': 'आगे बढ़ने के लिए अपनी जानकारी दर्ज करें।',
      'auth.signUpTitle': 'खाता बनाएं',
      'auth.signUpSubtitle': 'शुरू करने के लिए अपनी मूल जानकारी दर्ज करें।',
      'auth.firstName': 'पहला नाम',
      'auth.lastName': 'अंतिम नाम',
      'auth.email': 'ईमेल पता',
      'auth.password': 'पासवर्ड',
      'auth.accountTypeTitle': 'मैं मेसवाला का उपयोग करना चाहता हूं',
      'auth.customerAccountTitle': 'ग्राहक',
      'auth.customerAccountSubtitle': 'मेस से जुड़ें और अपना भोजन संभालें।',
      'auth.ownerAccountTitle': 'मेस मालिक',
      'auth.ownerAccountSubtitle': 'सत्यापन के लिए अपना मेस पंजीकृत करें।',
      'auth.signInButton': 'साइन इन',
      'auth.signUpButton': 'खाता बनाएं',
      'auth.noAccount': 'नए उपयोगकर्ता?',
      'auth.hasAccount': 'पहले से खाता है?',
      'auth.goToSignUp': 'खाता बनाएं',
      'auth.goToSignIn': 'साइन इन',
      'auth.signOut': 'साइन आउट',
      'auth.serverUnreachable':
          'सर्वर से संपर्क नहीं हो पा रहा। अपना कनेक्शन जांचें और फिर कोशिश करें।',
      'auth.sessionExpired':
          'आपका सेशन समाप्त हो गया है। कृपया फिर से साइन इन करें।',
      'auth.signedOut': 'आप साइन आउट हो गए हैं।',
      'auth.emailExists': 'इस ईमेल से खाता पहले से मौजूद है।',
      'validation.firstNameRequired': 'कृपया पहला नाम दर्ज करें।',
      'validation.lastNameRequired': 'कृपया अंतिम नाम दर्ज करें।',
      'validation.nameInvalid': 'नाम में केवल अक्षर और खाली जगह हो सकती है।',
      'validation.nameShort': 'नाम कम से कम 2 अक्षरों का होना चाहिए।',
      'validation.accountNameInvalid':
          'नाम में केवल अक्षर, खाली जगह, हाइफ़न, एपॉस्ट्रॉफ़ी और बिंदु हो सकते हैं, और नाम अक्षर से शुरू होना चाहिए।',
      'validation.accountNameLong': 'नाम अधिकतम 100 अक्षरों का हो सकता है।',
      'validation.emailRequired': 'कृपया ईमेल पता दर्ज करें।',
      'validation.emailInvalid': 'कृपया सही ईमेल पता दर्ज करें।',
      'validation.passwordRequired': 'कृपया पासवर्ड दर्ज करें।',
      'validation.passwordShort': 'पासवर्ड 8 से 20 अक्षरों का होना चाहिए।',
      'validation.passwordWeak':
          'पासवर्ड में अक्षर, अंक, एक बड़ा अक्षर (अंग्रेज़ी) और एक विशेष चिह्न (जैसे ! @ #) होना चाहिए।',
      'business.title': 'आप क्या करना चाहते हैं?',
      'business.subtitle':
          'एक विकल्प चुनें। बाद में आप और चीजें जोड़ सकते हैं।',
      'business.joinTitle': 'मेस से जुड़ें',
      'business.joinSubtitle':
          'छात्रों या ग्राहकों के लिए जिन्हें भोजन सेवा चाहिए।',
      'business.addTitle': 'मेस जोड़ें',
      'business.addSubtitle':
          'मालिकों के लिए जो अपना मेस पंजीकृत और प्रबंधित करना चाहते हैं।',
      'common.continue': 'आगे बढ़ें',
      'common.back': 'वापस',
      'common.retry': 'फिर कोशिश करें',
      'addMess.title': 'मेस जोड़ें',
      'addMess.subtitle':
          'इस प्रक्रिया में मेस की जानकारी, समय, पैकेज और मालिक की जानकारी ली जाएगी।',
      'addMess.form.title': 'अपना मेस जोड़ें',
      'addMess.form.subtitle':
          'इन चरणों को ध्यान से भरें। समीक्षा के बाद मेस सत्यापन के लिए जाएगा।',
      'addMess.basic.title': 'मेस की मूल जानकारी',
      'addMess.basic.subtitle': 'मेस का नाम, पता और संपर्क जानकारी दर्ज करें।',
      'addMess.basic.messName': 'मेस का नाम',
      'addMess.basic.phone': 'मोबाइल नंबर',
      'addMess.basic.address': 'पूरा पता',
      'addMess.basic.city': 'शहर या क्षेत्र',
      'addMess.basic.pincode': 'पिनकोड',
      'addMess.basic.description': 'छोटा विवरण',
      'addMess.options.title': 'भोजन और सेवा',
      'addMess.options.subtitle': 'केवल वही सेवाएं चुनें जो आपका मेस देता है।',
      'addMess.options.meals': 'उपलब्ध भोजन',
      'addMess.options.foodType': 'भोजन का प्रकार',
      'addMess.options.serviceType': 'सेवा का प्रकार',
      'addMess.timings.title': 'भोजन का समय',
      'addMess.timings.subtitle':
          'चुने गए भोजन के लिए शुरू और खत्म होने का समय सेट करें।',
      'addMess.timings.startTime': 'शुरू',
      'addMess.timings.endTime': 'समाप्त',
      'addMess.timings.selectTime': 'चुनें',
      'addMess.timings.closedDaysTitle': 'मेस बंद रहने के दिन',
      'addMess.timings.closedDaysSubtitle':
          'जिस दिन यह भोजन नहीं परोसा जाएगा, वे दिन चुनें।',
      'addMess.packages.title': 'पैकेज सेटअप',
      'addMess.packages.subtitle':
          'हर चुने गए भोजन के लिए मासिक या फ्लेक्सिबल पैकेज चुनें।',
      'addMess.packages.monthly': 'मासिक',
      'addMess.packages.flexible': 'फ्लेक्सिबल',
      'addMess.packages.monthlyPackage': 'मासिक पैकेज',
      'addMess.packages.flexiblePackage': 'फ्लेक्सिबल पैकेज',
      'addMess.packages.monthlyCoins': 'मासिक भोजन कॉइन',
      'addMess.packages.carryForward': 'बचे हुए कॉइन आगे ले जाएं?',
      'addMess.packages.carryForwardLimit': 'आगे ले जाने की सीमा',
      'addMess.packages.extendable': 'अतिरिक्त दिन दें?',
      'addMess.packages.extendedDays': 'अतिरिक्त दिन',
      'addMess.review.title': 'जानकारी जांचें',
      'addMess.review.subtitle':
          'सत्यापन के लिए भेजने से पहले सारी जानकारी जांच लें।',
      'addMess.review.submit': 'सत्यापन के लिए भेजें',
      'addMess.review.noOffDay': 'कोई बंद दिन नहीं',
      'addMess.defaultCoins.title': 'डिफॉल्ट कॉइन इस्तेमाल करें?',
      'addMess.defaultCoins.message':
          'कुछ मासिक कॉइन अभी भी 30 पर सेट हैं। क्या आप इसी डिफॉल्ट मान से आगे बढ़ना चाहते हैं?',
      'addMess.defaultCoins.edit': 'बदलें',
      'addMess.defaultCoins.use': 'डिफॉल्ट इस्तेमाल करें',
      'addMess.validation.messNameRequired': 'कृपया मेस का नाम दर्ज करें।',
      'addMess.validation.messNameShort':
          'मेस का नाम कम से कम 3 अक्षरों का होना चाहिए।',
      'addMess.validation.phoneRequired': 'कृपया मोबाइल नंबर दर्ज करें।',
      'addMess.validation.phoneInvalid':
          '6, 7, 8 या 9 से शुरू होने वाला सही 10 अंकों का मोबाइल नंबर दर्ज करें।',
      'addMess.validation.addressRequired': 'कृपया पूरा पता दर्ज करें।',
      'addMess.validation.cityRequired': 'कृपया शहर या क्षेत्र दर्ज करें।',
      'addMess.validation.cityInvalid':
          'शहर में केवल अक्षर, अंक, खाली जगह और हाइफन का उपयोग करें।',
      'addMess.validation.pincodeRequired': 'कृपया पिनकोड दर्ज करें।',
      'addMess.validation.pincodeInvalid':
          'पिनकोड 6 अंकों का होना चाहिए और 0 से शुरू नहीं हो सकता।',
      'addMess.validation.descriptionRequired': 'कृपया छोटा विवरण दर्ज करें।',
      'addMess.validation.mealRequired': 'कम से कम एक भोजन चुनें।',
      'addMess.validation.foodTypeRequired': 'कम से कम एक भोजन प्रकार चुनें।',
      'addMess.validation.serviceTypeRequired':
          'कम से कम एक सेवा प्रकार चुनें।',
      'addMess.validation.timingRequired':
          'हर चुने गए भोजन के लिए शुरू और खत्म होने का समय सेट करें।',
      'addMess.validation.timingInvalid':
          'शुरू और खत्म होने का समय अलग-अलग होना चाहिए।',
      'addMess.validation.offDaysInvalid': 'भोजन सभी 7 दिन बंद नहीं हो सकता।',
      'addMess.validation.packageRequired':
          'कम से कम एक भोजन के लिए मासिक या फ्लेक्सिबल पैकेज चुनें।',
      'addMess.validation.monthlyCoinsRequired':
          'मासिक भोजन कॉइन 0 से अधिक होने चाहिए।',
      'addMess.validation.carryForwardRequired':
          'आगे ले जाने की सीमा 0 से अधिक होनी चाहिए।',
      'addMess.validation.carryForwardTooHigh':
          'आगे ले जाने की सीमा मासिक कॉइन से अधिक नहीं हो सकती।',
      'addMess.validation.extendedDaysRequired':
          'अतिरिक्त दिन 0 से अधिक होने चाहिए।',
      'meal.breakfast': 'नाश्ता',
      'meal.lunch': 'दोपहर का भोजन',
      'meal.dinner': 'रात का भोजन',
      'food.veg': 'शाकाहारी',
      'food.nonVeg': 'मांसाहारी',
      'service.dineIn': 'मेस में खाना',
      'service.delivery': 'डिलीवरी',
      'day.monday': 'सोमवार',
      'day.tuesday': 'मंगलवार',
      'day.wednesday': 'बुधवार',
      'day.thursday': 'गुरुवार',
      'day.friday': 'शुक्रवार',
      'day.saturday': 'शनिवार',
      'day.sunday': 'रविवार',
      'customerForm.title': 'अपनी जानकारी दें',
      'customerForm.subtitle':
          'किसी भी मेस को खोजने या जुड़ने से पहले यह फॉर्म एक बार पूरा करें।',
      'customerForm.phone': 'मोबाइल नंबर',
      'customerForm.hometown': 'गृहनगर',
      'customerForm.favouriteDish': 'पसंदीदा पकवान',
      'customerForm.birthDate': 'जन्म तिथि',
      'customerForm.birthDatePickerTitle': 'जन्म तिथि चुनें',
      'customerForm.submit': 'मेस खोजने के लिए आगे बढ़ें',
      'customerForm.validation.phoneRequired': 'कृपया मोबाइल नंबर दर्ज करें।',
      'customerForm.validation.phoneInvalid':
          '6, 7, 8 या 9 से शुरू होने वाला सही 10 अंकों का मोबाइल नंबर दर्ज करें।',
      'customerForm.validation.hometownRequired':
          'कृपया अपना गृहनगर दर्ज करें।',
      'customerForm.validation.favouriteDishRequired':
          'कृपया अपना पसंदीदा पकवान दर्ज करें।',
      'customerForm.validation.birthDateRequired': 'कृपया जन्म तिथि चुनें।',
      'customerForm.validation.safeTextInvalid':
          'केवल अक्षर और खाली जगह का उपयोग करें (अधिकतम 100 अक्षर)।',
      'joinMess.title': 'मेस से जुड़ें',
      'joinMess.subtitle':
          'इस प्रक्रिया में आप मेस खोज सकेंगे या मेस कोड से जुड़ सकेंगे।',
      'joinMess.searchLabel': 'मेस खोजें',
      'joinMess.searchHint': 'मेस का नाम या इलाका लिखें',
      'joinMess.clearSearch': 'खोज साफ करें',
      'joinMess.filtersTitle': 'फिल्टर',
      'joinMess.foodType': 'भोजन का प्रकार',
      'joinMess.packageType': 'पैकेज का प्रकार',
    },
    'mr': {
      'welcome.title': 'मेसवाला मध्ये आपले स्वागत आहे',
      'welcome.subtitle':
          'मेसचे जेवण, सदस्य आणि पेमेंट एका सोप्या अ‍ॅपमध्ये सांभाळा.',
      'welcome.signIn': 'साइन इन',
      'welcome.signUp': 'खाते तयार करा',
      'welcome.language': 'भाषा',
      'auth.signInTitle': 'साइन इन',
      'auth.signInSubtitle': 'पुढे जाण्यासाठी तुमची माहिती भरा.',
      'auth.signUpTitle': 'खाते तयार करा',
      'auth.signUpSubtitle': 'सुरुवात करण्यासाठी मूलभूत माहिती भरा.',
      'auth.firstName': 'पहिले नाव',
      'auth.lastName': 'आडनाव',
      'auth.email': 'ईमेल पत्ता',
      'auth.password': 'पासवर्ड',
      'auth.accountTypeTitle': 'मला मेसवाला वापरायचे आहे',
      'auth.customerAccountTitle': 'ग्राहक',
      'auth.customerAccountSubtitle':
          'मेसमध्ये सामील व्हा आणि तुमचे जेवण सांभाळा.',
      'auth.ownerAccountTitle': 'मेस मालक',
      'auth.ownerAccountSubtitle': 'सत्यापनासाठी तुमचा मेस नोंदणी करा.',
      'auth.signInButton': 'साइन इन',
      'auth.signUpButton': 'खाते तयार करा',
      'auth.noAccount': 'नवीन वापरकर्ता?',
      'auth.hasAccount': 'आधीच खाते आहे?',
      'auth.goToSignUp': 'खाते तयार करा',
      'auth.goToSignIn': 'साइन इन',
      'auth.signOut': 'साइन आउट',
      'auth.serverUnreachable':
          'सर्व्हरशी संपर्क होत नाही. कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.',
      'auth.sessionExpired': 'तुमचे सेशन संपले आहे. कृपया पुन्हा साइन इन करा.',
      'auth.signedOut': 'तुम्ही साइन आउट झालात.',
      'auth.emailExists': 'या ईमेलने खाते आधीच अस्तित्वात आहे.',
      'validation.firstNameRequired': 'कृपया पहिले नाव भरा.',
      'validation.lastNameRequired': 'कृपया आडनाव भरा.',
      'validation.nameInvalid': 'नावात फक्त अक्षरे आणि मोकळी जागा वापरा.',
      'validation.nameShort': 'नाव किमान 2 अक्षरांचे असावे.',
      'validation.accountNameInvalid':
          'नावात फक्त अक्षरे, मोकळी जागा, हायफन, अपॉस्ट्रॉफी आणि बिंदू वापरता येतात, आणि नाव अक्षराने सुरू व्हावे.',
      'validation.accountNameLong': 'नाव जास्तीत जास्त 100 अक्षरांचे असावे.',
      'validation.emailRequired': 'कृपया ईमेल पत्ता भरा.',
      'validation.emailInvalid': 'कृपया योग्य ईमेल पत्ता भरा.',
      'validation.passwordRequired': 'कृपया पासवर्ड भरा.',
      'validation.passwordShort': 'पासवर्ड 8 ते 20 अक्षरांचा असावा.',
      'validation.passwordWeak':
          'पासवर्डमध्ये अक्षर, अंक, एक मोठे अक्षर (इंग्रजी) आणि एक विशेष चिन्ह (उदा. ! @ #) असावे.',
      'business.title': 'तुम्हाला काय करायचे आहे?',
      'business.subtitle': 'एक पर्याय निवडा. नंतर तुम्ही अजून जोडू शकता.',
      'business.joinTitle': 'मेसमध्ये सामील व्हा',
      'business.joinSubtitle':
          'जेवण सेवा हवी असलेल्या विद्यार्थी किंवा ग्राहकांसाठी.',
      'business.addTitle': 'मेस जोडा',
      'business.addSubtitle':
          'स्वतःचा मेस नोंदणी आणि व्यवस्थापित करू इच्छिणाऱ्या मालकांसाठी.',
      'common.continue': 'पुढे जा',
      'common.back': 'मागे',
      'common.retry': 'पुन्हा प्रयत्न करा',
      'addMess.title': 'मेस जोडा',
      'addMess.subtitle':
          'या प्रक्रियेत मेसची माहिती, वेळा, पॅकेज आणि मालकाची माहिती घेतली जाईल.',
      'addMess.form.title': 'तुमचा मेस जोडा',
      'addMess.form.subtitle':
          'ही पायरी काळजीपूर्वक भरा. पुनरावलोकनानंतर मेस सत्यापनासाठी जाईल.',
      'addMess.basic.title': 'मेसची मूलभूत माहिती',
      'addMess.basic.subtitle': 'मेसचे नाव, पत्ता आणि संपर्क माहिती भरा.',
      'addMess.basic.messName': 'मेसचे नाव',
      'addMess.basic.phone': 'मोबाइल नंबर',
      'addMess.basic.address': 'पूर्ण पत्ता',
      'addMess.basic.city': 'शहर किंवा परिसर',
      'addMess.basic.pincode': 'पिनकोड',
      'addMess.basic.description': 'लहान वर्णन',
      'addMess.options.title': 'जेवण आणि सेवा',
      'addMess.options.subtitle': 'तुमचा मेस ज्या सेवा देतो त्या निवडा.',
      'addMess.options.meals': 'उपलब्ध जेवण',
      'addMess.options.foodType': 'जेवणाचा प्रकार',
      'addMess.options.serviceType': 'सेवेचा प्रकार',
      'addMess.timings.title': 'जेवणाच्या वेळा',
      'addMess.timings.subtitle':
          'निवडलेल्या जेवणासाठी सुरू आणि समाप्त वेळ सेट करा.',
      'addMess.timings.startTime': 'सुरू',
      'addMess.timings.endTime': 'समाप्त',
      'addMess.timings.selectTime': 'निवडा',
      'addMess.timings.closedDaysTitle': 'मेस बंद असलेले दिवस',
      'addMess.timings.closedDaysSubtitle':
          'ज्या दिवशी हे जेवण दिले जाणार नाही ते दिवस निवडा.',
      'addMess.packages.title': 'पॅकेज सेटअप',
      'addMess.packages.subtitle':
          'प्रत्येक निवडलेल्या जेवणासाठी मासिक किंवा फ्लेक्सिबल पॅकेज निवडा.',
      'addMess.packages.monthly': 'मासिक',
      'addMess.packages.flexible': 'फ्लेक्सिबल',
      'addMess.packages.monthlyPackage': 'मासिक पॅकेज',
      'addMess.packages.flexiblePackage': 'फ्लेक्सिबल पॅकेज',
      'addMess.packages.monthlyCoins': 'मासिक जेवण कॉइन',
      'addMess.packages.carryForward': 'उरलेले कॉइन पुढे न्यावे?',
      'addMess.packages.carryForwardLimit': 'पुढे नेण्याची मर्यादा',
      'addMess.packages.extendable': 'अतिरिक्त दिवस द्यायचे?',
      'addMess.packages.extendedDays': 'अतिरिक्त दिवस',
      'addMess.review.title': 'माहिती तपासा',
      'addMess.review.subtitle':
          'सत्यापनासाठी पाठवण्यापूर्वी सर्व माहिती तपासा.',
      'addMess.review.submit': 'सत्यापनासाठी पाठवा',
      'addMess.review.noOffDay': 'बंद दिवस नाही',
      'addMess.defaultCoins.title': 'डिफॉल्ट कॉइन वापरायचे?',
      'addMess.defaultCoins.message':
          'काही मासिक कॉइन अजूनही 30 वर सेट आहेत. या डिफॉल्ट मूल्यासह पुढे जायचे का?',
      'addMess.defaultCoins.edit': 'बदला',
      'addMess.defaultCoins.use': 'डिफॉल्ट वापरा',
      'addMess.validation.messNameRequired': 'कृपया मेसचे नाव भरा.',
      'addMess.validation.messNameShort': 'मेसचे नाव किमान 3 अक्षरांचे असावे.',
      'addMess.validation.phoneRequired': 'कृपया मोबाइल नंबर भरा.',
      'addMess.validation.phoneInvalid':
          '6, 7, 8 किंवा 9 ने सुरू होणारा योग्य 10 अंकी मोबाइल नंबर भरा.',
      'addMess.validation.addressRequired': 'कृपया पूर्ण पत्ता भरा.',
      'addMess.validation.cityRequired': 'कृपया शहर किंवा परिसर भरा.',
      'addMess.validation.cityInvalid':
          'शहरात फक्त अक्षरे, अंक, मोकळी जागा आणि हायफन वापरा.',
      'addMess.validation.pincodeRequired': 'कृपया पिनकोड भरा.',
      'addMess.validation.pincodeInvalid':
          'पिनकोड 6 अंकी असावा आणि 0 ने सुरू होऊ नये.',
      'addMess.validation.descriptionRequired': 'कृपया लहान वर्णन भरा.',
      'addMess.validation.mealRequired': 'किमान एक जेवण निवडा.',
      'addMess.validation.foodTypeRequired': 'किमान एक जेवण प्रकार निवडा.',
      'addMess.validation.serviceTypeRequired': 'किमान एक सेवा प्रकार निवडा.',
      'addMess.validation.timingRequired':
          'प्रत्येक निवडलेल्या जेवणासाठी सुरू आणि समाप्त वेळ सेट करा.',
      'addMess.validation.timingInvalid':
          'सुरू आणि समाप्त वेळ वेगळी असावी.',
      'addMess.validation.offDaysInvalid': 'जेवण सर्व 7 दिवस बंद असू शकत नाही.',
      'addMess.validation.packageRequired':
          'किमान एका जेवणासाठी मासिक किंवा फ्लेक्सिबल पॅकेज निवडा.',
      'addMess.validation.monthlyCoinsRequired':
          'मासिक जेवण कॉइन 0 पेक्षा जास्त असावेत.',
      'addMess.validation.carryForwardRequired':
          'पुढे नेण्याची मर्यादा 0 पेक्षा जास्त असावी.',
      'addMess.validation.carryForwardTooHigh':
          'पुढे नेण्याची मर्यादा मासिक कॉइनपेक्षा जास्त असू शकत नाही.',
      'addMess.validation.extendedDaysRequired':
          'अतिरिक्त दिवस 0 पेक्षा जास्त असावेत.',
      'meal.breakfast': 'नाश्ता',
      'meal.lunch': 'दुपारचे जेवण',
      'meal.dinner': 'रात्रीचे जेवण',
      'food.veg': 'शाकाहारी',
      'food.nonVeg': 'मांसाहारी',
      'service.dineIn': 'मेसमध्ये जेवण',
      'service.delivery': 'डिलीव्हरी',
      'day.monday': 'सोमवार',
      'day.tuesday': 'मंगळवार',
      'day.wednesday': 'बुधवार',
      'day.thursday': 'गुरुवार',
      'day.friday': 'शुक्रवार',
      'day.saturday': 'शनिवार',
      'day.sunday': 'रविवार',
      'customerForm.title': 'तुमची माहिती द्या',
      'customerForm.subtitle':
          'कोणताही मेस शोधण्यापूर्वी किंवा सामील होण्यापूर्वी हा फॉर्म एकदा पूर्ण करा.',
      'customerForm.phone': 'मोबाइल नंबर',
      'customerForm.hometown': 'मूळ गाव',
      'customerForm.favouriteDish': 'आवडता पदार्थ',
      'customerForm.birthDate': 'जन्म तारीख',
      'customerForm.birthDatePickerTitle': 'जन्म तारीख निवडा',
      'customerForm.submit': 'मेस शोधण्यासाठी पुढे जा',
      'customerForm.validation.phoneRequired': 'कृपया मोबाइल नंबर भरा.',
      'customerForm.validation.phoneInvalid':
          '6, 7, 8 किंवा 9 ने सुरू होणारा योग्य 10 अंकी मोबाइल नंबर भरा.',
      'customerForm.validation.hometownRequired': 'कृपया तुमचे मूळ गाव भरा.',
      'customerForm.validation.favouriteDishRequired':
          'कृपया तुमचा आवडता पदार्थ भरा.',
      'customerForm.validation.birthDateRequired': 'कृपया जन्म तारीख निवडा.',
      'customerForm.validation.safeTextInvalid':
          'फक्त अक्षरे आणि मोकळी जागा वापरा (जास्तीत जास्त 100 अक्षरे).',
      'joinMess.title': 'मेसमध्ये सामील व्हा',
      'joinMess.subtitle':
          'या प्रक्रियेत तुम्ही मेस शोधू शकता किंवा मेस कोड वापरून सामील होऊ शकता.',
      'joinMess.searchLabel': 'मेस शोधा',
      'joinMess.searchHint': 'मेसचे नाव किंवा परिसर लिहा',
      'joinMess.clearSearch': 'शोध साफ करा',
      'joinMess.filtersTitle': 'फिल्टर',
      'joinMess.foodType': 'जेवणाचा प्रकार',
      'joinMess.packageType': 'पॅकेजचा प्रकार',
    },
  };
}
