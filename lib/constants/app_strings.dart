class AppStrings {
  final String appName;
  final String home;
  final String progress;
  final String settings;
  final String login;
  final String register;
  final String email;
  final String password;
  final String confirmPassword;
  final String fullName;
  final String loginButton;
  final String registerButton;
  final String noAccount;
  final String haveAccount;
  final String forgotPassword;
  final String resetPassword;
  final String resetSent;
  final String logout;
  final String logoutConfirm;
  final String cancel;
  final String confirm;
  final String save;
  final String delete;
  final String add;
  final String edit;
  final String todayTasks;
  final String noTasksToday;
  final String completedOf;
  final String streak;
  final String days;
  final String categoryPrayers;
  final String categoryFasting;
  final String categoryDhikr;
  final String categoryQuran;
  final String categoryOther;
  final String weeklyProgress;
  final String monthlyStats;
  final String completionRate;
  final String totalCompleted;
  final String bestStreak;
  final String language;
  final String arabic;
  final String english;
  final String notifications;
  final String notificationTime;
  final String setReminder;
  final String manageTasks;
  final String addCustomTask;
  final String taskNameEn;
  final String taskNameAr;
  final String frequency;
  final String daily;
  final String weeklyMonday;
  final String weeklyThursday;
  final String weeklyFriday;
  final String monthlyWhiteDays;
  final String enableTask;
  final String disableTask;
  final String customTasks;
  final String predefinedTasks;
  final String profile;
  final String greeting;
  final String greetingMorning;
  final String greetingAfternoon;
  final String greetingEvening;
  final String taskAddedSuccess;
  final String taskDeletedSuccess;
  final String errorGeneral;
  final String errorEmail;
  final String errorPassword;
  final String errorPasswordMatch;
  final String errorName;
  final String passwordResetSent;
  final String category;
  final String selectCategory;
  final String selectFrequency;
  final String darkMode;
  final String appearance;
  final String account;
  final String version;

  const AppStrings({
    required this.appName,
    required this.home,
    required this.progress,
    required this.settings,
    required this.login,
    required this.register,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.fullName,
    required this.loginButton,
    required this.registerButton,
    required this.noAccount,
    required this.haveAccount,
    required this.forgotPassword,
    required this.resetPassword,
    required this.resetSent,
    required this.logout,
    required this.logoutConfirm,
    required this.cancel,
    required this.confirm,
    required this.save,
    required this.delete,
    required this.add,
    required this.edit,
    required this.todayTasks,
    required this.noTasksToday,
    required this.completedOf,
    required this.streak,
    required this.days,
    required this.categoryPrayers,
    required this.categoryFasting,
    required this.categoryDhikr,
    required this.categoryQuran,
    required this.categoryOther,
    required this.weeklyProgress,
    required this.monthlyStats,
    required this.completionRate,
    required this.totalCompleted,
    required this.bestStreak,
    required this.language,
    required this.arabic,
    required this.english,
    required this.notifications,
    required this.notificationTime,
    required this.setReminder,
    required this.manageTasks,
    required this.addCustomTask,
    required this.taskNameEn,
    required this.taskNameAr,
    required this.frequency,
    required this.daily,
    required this.weeklyMonday,
    required this.weeklyThursday,
    required this.weeklyFriday,
    required this.monthlyWhiteDays,
    required this.enableTask,
    required this.disableTask,
    required this.customTasks,
    required this.predefinedTasks,
    required this.profile,
    required this.greeting,
    required this.greetingMorning,
    required this.greetingAfternoon,
    required this.greetingEvening,
    required this.taskAddedSuccess,
    required this.taskDeletedSuccess,
    required this.errorGeneral,
    required this.errorEmail,
    required this.errorPassword,
    required this.errorPasswordMatch,
    required this.errorName,
    required this.passwordResetSent,
    required this.category,
    required this.selectCategory,
    required this.selectFrequency,
    required this.darkMode,
    required this.appearance,
    required this.account,
    required this.version,
  });
}

final Map<String, AppStrings> appTranslations = {
  'en': const AppStrings(
    appName: 'Sunnah Tracker',
    home: 'Home',
    progress: 'Progress',
    settings: 'Settings',
    login: 'Login',
    register: 'Register',
    email: 'Email',
    password: 'Password',
    confirmPassword: 'Confirm Password',
    fullName: 'Full Name',
    loginButton: 'Login',
    registerButton: 'Create Account',
    noAccount: "Don't have an account? ",
    haveAccount: 'Already have an account? ',
    forgotPassword: 'Forgot Password?',
    resetPassword: 'Reset Password',
    resetSent: 'Reset link sent to your email',
    logout: 'Logout',
    logoutConfirm: 'Are you sure you want to logout?',
    cancel: 'Cancel',
    confirm: 'Confirm',
    save: 'Save',
    delete: 'Delete',
    add: 'Add',
    edit: 'Edit',
    todayTasks: "Today's Sunnah",
    noTasksToday: 'No tasks scheduled for today',
    completedOf: 'completed of',
    streak: 'Day Streak',
    days: 'days',
    categoryPrayers: 'Prayers',
    categoryFasting: 'Fasting',
    categoryDhikr: 'Dhikr & Du\'a',
    categoryQuran: 'Quran',
    categoryOther: 'Other Sunnah',
    weeklyProgress: 'Weekly Progress',
    monthlyStats: 'Monthly Stats',
    completionRate: 'Completion Rate',
    totalCompleted: 'Total Completed',
    bestStreak: 'Best Streak',
    language: 'Language',
    arabic: 'Arabic',
    english: 'English',
    notifications: 'Notifications',
    notificationTime: 'Reminder Time',
    setReminder: 'Set Reminder',
    manageTasks: 'Manage Tasks',
    addCustomTask: 'Add Custom Task',
    taskNameEn: 'Task Name (English)',
    taskNameAr: 'Task Name (Arabic)',
    frequency: 'Frequency',
    daily: 'Daily',
    weeklyMonday: 'Every Monday',
    weeklyThursday: 'Every Thursday',
    weeklyFriday: 'Every Friday',
    monthlyWhiteDays: 'White Days (13th-15th)',
    enableTask: 'Enable',
    disableTask: 'Disable',
    customTasks: 'Custom Tasks',
    predefinedTasks: 'Sunnah Tasks',
    profile: 'Profile',
    greeting: 'Welcome back',
    greetingMorning: 'Good Morning',
    greetingAfternoon: 'Good Afternoon',
    greetingEvening: 'Good Evening',
    taskAddedSuccess: 'Task added successfully',
    taskDeletedSuccess: 'Task deleted',
    errorGeneral: 'Something went wrong. Please try again.',
    errorEmail: 'Please enter a valid email',
    errorPassword: 'Password must be at least 6 characters',
    errorPasswordMatch: 'Passwords do not match',
    errorName: 'Please enter your name',
    passwordResetSent: 'Password reset email sent',
    category: 'Category',
    selectCategory: 'Select Category',
    selectFrequency: 'Select Frequency',
    darkMode: 'Dark Mode',
    appearance: 'Appearance',
    account: 'Account',
    version: 'Version',
  ),
  'ar': const AppStrings(
    appName: 'متتبع السنة',
    home: 'الرئيسية',
    progress: 'التقدم',
    settings: 'الإعدادات',
    login: 'تسجيل الدخول',
    register: 'إنشاء حساب',
    email: 'البريد الإلكتروني',
    password: 'كلمة المرور',
    confirmPassword: 'تأكيد كلمة المرور',
    fullName: 'الاسم الكامل',
    loginButton: 'تسجيل الدخول',
    registerButton: 'إنشاء حساب',
    noAccount: 'ليس لديك حساب؟ ',
    haveAccount: 'لديك حساب بالفعل؟ ',
    forgotPassword: 'نسيت كلمة المرور؟',
    resetPassword: 'إعادة تعيين كلمة المرور',
    resetSent: 'تم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني',
    logout: 'تسجيل الخروج',
    logoutConfirm: 'هل أنت متأكد من تسجيل الخروج؟',
    cancel: 'إلغاء',
    confirm: 'تأكيد',
    save: 'حفظ',
    delete: 'حذف',
    add: 'إضافة',
    edit: 'تعديل',
    todayTasks: 'سنن اليوم',
    noTasksToday: 'لا توجد مهام مجدولة لليوم',
    completedOf: 'مكتمل من',
    streak: 'أيام متتالية',
    days: 'أيام',
    categoryPrayers: 'الصلوات',
    categoryFasting: 'الصيام',
    categoryDhikr: 'الذكر والدعاء',
    categoryQuran: 'القرآن الكريم',
    categoryOther: 'سنن أخرى',
    weeklyProgress: 'التقدم الأسبوعي',
    monthlyStats: 'إحصائيات الشهر',
    completionRate: 'نسبة الإنجاز',
    totalCompleted: 'إجمالي المكتملة',
    bestStreak: 'أفضل سلسلة',
    language: 'اللغة',
    arabic: 'العربية',
    english: 'الإنجليزية',
    notifications: 'الإشعارات',
    notificationTime: 'وقت التذكير',
    setReminder: 'تعيين تذكير',
    manageTasks: 'إدارة المهام',
    addCustomTask: 'إضافة مهمة مخصصة',
    taskNameEn: 'اسم المهمة (بالإنجليزية)',
    taskNameAr: 'اسم المهمة (بالعربية)',
    frequency: 'التكرار',
    daily: 'يومي',
    weeklyMonday: 'كل اثنين',
    weeklyThursday: 'كل خميس',
    weeklyFriday: 'كل جمعة',
    monthlyWhiteDays: 'الأيام البيض (13-15)',
    enableTask: 'تفعيل',
    disableTask: 'تعطيل',
    customTasks: 'مهام مخصصة',
    predefinedTasks: 'سنن نبوية',
    profile: 'الملف الشخصي',
    greeting: 'مرحباً بعودتك',
    greetingMorning: 'صباح الخير',
    greetingAfternoon: 'مساء الخير',
    greetingEvening: 'مساء النور',
    taskAddedSuccess: 'تمت إضافة المهمة بنجاح',
    taskDeletedSuccess: 'تم حذف المهمة',
    errorGeneral: 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',
    errorEmail: 'يرجى إدخال بريد إلكتروني صحيح',
    errorPassword: 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل',
    errorPasswordMatch: 'كلمتا المرور غير متطابقتين',
    errorName: 'يرجى إدخال اسمك',
    passwordResetSent: 'تم إرسال بريد إعادة تعيين كلمة المرور',
    category: 'الفئة',
    selectCategory: 'اختر الفئة',
    selectFrequency: 'اختر التكرار',
    darkMode: 'الوضع الداكن',
    appearance: 'المظهر',
    account: 'الحساب',
    version: 'الإصدار',
  ),
};

AppStrings t(String locale) => appTranslations[locale] ?? appTranslations['en']!;
