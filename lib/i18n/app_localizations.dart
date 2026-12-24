import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// DayLife localization.
///
/// V1 ships English only. The [delegate] already supports the six supported
/// locales so V2 only needs to add the remaining JSON/ARB translation bundles —
/// no architecture change. [load] falls back to English for any locale that
/// has not been translated yet.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
    Locale('ja'),
    Locale('pt'),
  ];

  static const Map<String, String> en = {
    'appName': 'DayLife',
    'login': 'Log in',
    'signup': 'Sign up',
    'logout': 'Log out',
    'email': 'Email',
    'password': 'Password',
    'fullName': 'Full name',
    'forgotPassword': 'Forgot password?',
    'continueAsGuest': 'Continue as guest',
    'home': 'Home',
    'tasks': 'Tasks',
    'routines': 'Routines',
    'calendar': 'Calendar',
    'timeline': 'Timeline',
    'reminders': 'Reminders',
    'statistics': 'Statistics',
    'settings': 'Settings',
    'newTask': 'New task',
    'editTask': 'Edit task',
    'title': 'Title',
    'description': 'Description',
    'dueDate': 'Due date',
    'category': 'Category',
    'priority': 'Priority',
    'low': 'Low',
    'medium': 'Medium',
    'high': 'High',
    'save': 'Save',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'newEvent': 'New event',
    'newReminder': 'New reminder',
    'saveAsGuest': 'Sign in to save',
    'guestNotice': 'You are in guest mode. Your changes are kept on this device only. Sign in to keep them forever.',
    'notificationsEnabled': 'Enable notifications',
    'language': 'Language',
    'theme': 'Theme',
    'systemTheme': 'System',
    'light': 'Light',
    'dark': 'Dark',
    'appearance': 'Appearance',
    'deleteAccount': 'Delete account',
    'about': 'About',
    'syncNow': 'Sync now',
    'completed': 'Completed',
    'pending': 'Pending',
    'today': 'Today',
    'thisWeek': 'This week',
    'allTime': 'All time',
    'completions': 'Completions',
    'streak': 'Day streak',
    'completionRate': 'Completion rate',
    'search': 'Search',
    'emptyTasks': 'No tasks yet. Tap + to add one.',
    'emptyRoutines': 'No routines yet. Build your first habit.',
    'emptyEvents': 'No events on this day.',
    'emptyReminders': 'No reminders set.',
    'testNotification': 'Send test notification',
  };

  static Map<String, String> _translate(Locale locale) {
    // V1: English only. V2 adds the other five bundles here.
    return en;
  }

  String t(String key) => _translate(locale)[key] ?? key;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales
      .map((l) => l.languageCode)
      .contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;

  @override
  Future<void> unload(AppLocalizations localizations) async {}
}

/// Convenience access from within a widget tree.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => Localizations.of<AppLocalizations>(this, AppLocalizations)!;
}

/// Global locale list shared by [MaterialApp] so Material widgets can localize
/// built-in strings (date formatting, dialogs, etc.).
List<LocalizationsDelegate> appLocalizationsDelegates() => const [
      AppLocalizationsDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];
