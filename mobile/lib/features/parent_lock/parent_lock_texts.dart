// Arabic texts of the parents' lock, kept in one place.
class ParentLockTexts {
  const ParentLockTexts._();

  // Loading.
  static const String loadError = 'حصلت مشكلة في فتح إعدادات القفل.';
  static const String tryAgain = 'نجرّب تاني';

  // Setup: creating the PIN.
  static const String setupTitle = 'قفل جزء الأهل';
  static const String createPinTitle = 'اعملوا رقم سري (PIN)';
  static const String createPinHint =
      '٤ أرقام بتفتح جزء الأهل، عشان الطفل مايدخلوش لوحده.';
  static const String confirmPinTitle = 'اكتبوا الرقم السري تاني';
  static const String confirmPinHint = 'عشان نتأكد إنه مكتوب صح.';
  static const String pinsDoNotMatch = 'الرقمين مش زي بعض. نبدأ من الأول.';
  static const String pinSaveError = 'ماقدرناش نحفظ الرقم السري. جرّبوا تاني.';

  // Setup: what fingerprint or face means.
  static const String biometricsNote =
      'التليفون فيه بصمة أو وش، فهتفتحوا بيهم جزء الأهل، والرقم السري هيبقى احتياطي. '
      '$biometricsWarning تقدروا تغيّروا ده من إعدادات الأهل.';

  // Turning on fingerprint or face.
  static const String biometricsWarningTitle = 'الفتح بالبصمة أو الوش';
  static const String biometricsWarning =
      'أي بصمة أو وش متسجل على التليفون هيقدر يفتح جزء الأهل. لو بصمة الطفل أو وشه متسجل على التليفون، الأحسن تختاروا "بالرقم السري بس".';
  static const String turnOn = 'تشغيل';

  // Optional account.
  static const String accountTitle = 'حساب Google (اختياري)';
  static const String accountBody =
      'لو ربطتوا حساب Google، تقدروا تعملوا رقم سري جديد لو نسيتوه. التطبيق كله بيشتغل عادي من غير حساب.';
  static const String signInWithGoogle = 'تسجيل الدخول بـ Google';
  static const String notNow = 'مش دلوقتي';
  static const String signInError =
      'ماقدرناش نسجّل الدخول بـ Google. اتأكدوا من النت وجرّبوا تاني.';

  // Warning: PIN only, no account.
  static const String noRecoveryTitle = 'خلّوا بالكم';
  static const String noRecoveryBody =
      'لو نسيتوا الرقم السري ومفيش حساب مربوط، الحل الوحيد هو مسح داتا التطبيق من إعدادات التليفون، وده هيمسح كل داتا الطفل.';
  static const String understood = 'فهمت';
  static const String linkAccountInstead = 'أربط حساب Google';

  // Unlock.
  static const String unlockTitle = 'جزء الأهل';
  static const String unlockHint = 'اكتبوا الرقم السري';
  static const String confirmWipeTitle = 'تأكيد مسح كل الداتا';
  static const String biometricReason = 'افتحوا جزء الأهل';
  static const String confirmWipeReason = 'أكدوا مسح كل الداتا';
  static const String useBiometrics = 'الفتح بالبصمة أو الوش';
  static const String forgotPin = 'نسيت الرقم السري؟';
  static const String close = 'رجوع';
  static const String deleteDigit = 'مسح آخر رقم';
  static const String accessHandleLabel = 'جزء الأهل. اسحبوا لجوه عشان تفتحوه';

  static String wrongPin(int attemptsLeft) => attemptsLeft == 1
      ? 'رقم غلط. فاضل محاولة واحدة.'
      : 'رقم غلط. فاضل $attemptsLeft محاولات.';

  // Rounded up, so a full minute shows as 60 and the last second as 1.
  static String lockedFor(Duration remaining) =>
      'محاولات غلط كتير. استنوا ${(remaining.inMilliseconds / 1000).ceil()} ثانية.';

  // The phone's fingerprint and face dialog.
  static const String biometricDialogTitle = 'جزء الأهل';
  static const String biometricDialogHint = 'حطّوا البصمة أو بصّوا للتليفون';
  static const String usePinInstead = 'استخدام الرقم السري';

  // Asking again after the phone was handed to someone else.
  static const String relockTitle = 'جزء الأهل مقفول';
  static const String relockBody =
      'رجّعوا التليفون للأهل عشان يفتحوه ويكمّلوا.';
  static const String relockOpen = 'فتح جزء الأهل';
  static const String relockToChild = 'رجوع لصفحة الطفل';

  // Forgot PIN.
  static const String recoveryTitle = 'نسيتوا الرقم السري؟';
  static const String recoveryBody =
      'سجّلوا الدخول بنفس حساب Google المربوط، وبعدها تعملوا رقم سري جديد.';
  static const String recoveryBodyBiometrics =
      'أكّدوا بالبصمة أو الوش، وبعدها تعملوا رقم سري جديد.';
  static const String recoveryBodyBoth =
      'أكّدوا بالبصمة أو الوش، أو سجّلوا الدخول بنفس حساب Google المربوط، وبعدها تعملوا رقم سري جديد.';
  static const String confirmWithBiometrics = 'التأكيد بالبصمة أو الوش';
  static const String recoveryBiometricReason =
      'أكّدوا عشان تعملوا رقم سري جديد';
  static const String differentAccount =
      'الحساب ده مش هو الحساب المربوط بالتطبيق.';
  static const String newPinTitle = 'اعملوا رقم سري جديد';

  // Parents' settings.
  static const String settingsTitle = 'إعدادات الأهل';
  static const String unlockSection = 'طريقة فتح جزء الأهل';
  static const String biometricsSwitch = 'الفتح بالبصمة أو الوش';
  static const String biometricsSwitchOn = 'والرقم السري احتياطي';
  static const String biometricsSwitchOff = 'بالرقم السري بس';
  static const String noBiometricsOnPhone =
      'التليفون مفيهوش بصمة أو وش متسجلين، فالفتح بالرقم السري.';
  static const String accountSection = 'الحساب';
  static const String linkedAs = 'مربوط بـ';
  static const String unlink = 'إلغاء الربط';
  static const String unlinkConfirm =
      'لو لغيتوا الربط، مش هتقدروا تعملوا رقم سري جديد لو نسيتوه.';
  static const String noAccount = 'مفيش حساب مربوط';
  static const String backupOff =
      'الـ backup مقفول. لو التطبيق اتمسح من التليفون، داتا الطفل هتضيع. سجّلوا الدخول بـ Google عشان تتحفظ.';

  // Changing the PIN.
  static const String changePin = 'تغيير الرقم السري';
  static const String changePinConfirmTitle = 'تأكيد تغيير الرقم السري';
  static const String changePinReason = 'أكّدوا عشان تغيّروا الرقم السري';
  static const String newPinHint = '٤ أرقام جديدة بتفتح جزء الأهل.';
  static const String pinChanged = 'الرقم السري اتغيّر.';
  static const String dataSection = 'الداتا';
  static const String wipeData = 'مسح كل الداتا';
  static const String wipeDataHint =
      'بيمسح الرقم السري والحساب المربوط وكل داتا الطفل من التليفون.';
  static const String wipeConfirmBody =
      'متأكدين؟ كل داتا الطفل والإعدادات هتتمسح، ومش هينفع نرجّعها.';
  static const String wipe = 'مسح';
  static const String cancel = 'إلغاء';
  static const String continueAction = 'كمّلوا';
}
