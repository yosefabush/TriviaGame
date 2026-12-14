import 'package:material_ui/material_ui.dart';

import '../data/player_repository.dart';

/// UI text in English and Hebrew (ported from `uimessages_en/iw.properties`).
///
/// A plain map keeps the two supported languages side by side and avoids a
/// code-generation step. Hebrew switches the whole app to right-to-left.
class S {
  const S(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('en'), Locale('he')];

  static S of(BuildContext context) => S(Localizations.localeOf(context));

  bool get isHebrew => locale.languageCode == 'he';

  String _t(String key) => (isHebrew ? _he : _en)[key] ?? _en[key] ?? key;

  String get appTitle => _t('appTitle');
  String get userName => _t('userName');
  String get password => _t('password');
  String get confirmPassword => _t('confirmPassword');
  String get logIn => _t('logIn');
  String get logOut => _t('logOut');
  String get signUp => _t('signUp');
  String get signUpTitle => _t('signUpTitle');
  String get noAccount => _t('noAccount');
  String get signUpSuccess => _t('signUpSuccess');
  String get back => _t('back');
  String get save => _t('save');
  String get editProfile => _t('editProfile');
  String get profileUpdated => _t('profileUpdated');
  String get singlePlayer => _t('singlePlayer');
  String get oneVsOne => _t('oneVsOne');
  String get highScores => _t('highScores');
  String get top5 => _t('top5');
  String get noScoresYet => _t('noScoresYet');
  String get chooseLevel => _t('chooseLevel');
  String get random => _t('random');
  String get howManyQuestions => _t('howManyQuestions');
  String get startGame => _t('startGame');
  String get bestScore => _t('bestScore');
  String get points => _t('points');
  String get level => _t('level');
  String get ok => _t('ok');
  String get next => _t('next');
  String get finish => _t('finish');
  String get exit => _t('exit');
  String get newGame => _t('newGame');
  String get about => _t('about');
  String get aboutText => _t('aboutText');
  String get language => _t('language');
  String get yes => _t('yes');
  String get no => _t('no');
  String get areYouSureExit => _t('areYouSureExit');
  String get areYouSureNewGame => _t('areYouSureNewGame');
  String get didNotChooseAnswer => _t('didNotChooseAnswer');
  String get typeYourAnswer => _t('typeYourAnswer');
  String get trueLabel => _t('true');
  String get falseLabel => _t('false');
  String get correct => _t('correct');
  String get wrong => _t('wrong');
  String get gameOver => _t('gameOver');
  String get newHighScore => _t('newHighScore');
  String get youCanDoBetter => _t('youCanDoBetter');
  String get correctAnswers => _t('correctAnswers');
  String get wrongAnswers => _t('wrongAnswers');
  String get totalScore => _t('totalScore');
  String get music => _t('music');
  String get player2Name => _t('player2Name');
  String get passDevice => _t('passDevice');
  String get ready => _t('ready');
  String get draw => _t('draw');
  String get noQuestions => _t('noQuestions');
  String get date => _t('date');
  String get score => _t('score');

  String welcome(String name) => _t('welcome').replaceAll('{name}', name);
  String questionOf(int n, int total) =>
      _t('questionOf').replaceAll('{n}', '$n').replaceAll('{total}', '$total');
  String turnOf(String name) => _t('turnOf').replaceAll('{name}', name);
  String wins(String name) => _t('wins').replaceAll('{name}', name);
  String correctAnswerWas(String answer) =>
      _t('correctAnswerWas').replaceAll('{answer}', answer);
  String levelName(int level) => level == 0 ? random : '$level';

  String accountError(AccountError e) => switch (e) {
        AccountError.emptyField => _t('errEmpty'),
        AccountError.numericUserName => _t('errNumericName'),
        AccountError.passwordTooShort =>
          _t('errShortPassword').replaceAll('{n}', '$minPasswordLength'),
        AccountError.passwordsDoNotMatch => _t('errMismatch'),
        AccountError.userNameTaken => _t('errTaken'),
        AccountError.wrongCredentials => _t('errCredentials'),
      };

  static const _en = {
    'appTitle': 'Trivia',
    'userName': 'User name',
    'password': 'Password',
    'confirmPassword': 'Confirm password',
    'logIn': 'Log in',
    'logOut': 'Log out',
    'signUp': 'Sign up',
    'signUpTitle': 'New user',
    'noAccount': "Don't have an account? Sign up",
    'signUpSuccess': 'Account created. Please log in.',
    'back': 'Back',
    'save': 'Save',
    'editProfile': 'Edit profile',
    'profileUpdated': 'Profile updated',
    'singlePlayer': 'Single player',
    'oneVsOne': '1 vs 1',
    'highScores': 'High scores',
    'top5': 'Top 5 scores',
    'noScoresYet': 'No scores yet',
    'chooseLevel': 'Choose level',
    'random': 'Random',
    'howManyQuestions': 'How many questions?',
    'startGame': 'Start game',
    'bestScore': 'Your best score:',
    'points': 'Points',
    'level': 'Level',
    'ok': 'OK',
    'next': 'Next',
    'finish': 'Finish',
    'exit': 'Exit',
    'newGame': 'New game',
    'about': 'About',
    'aboutText': 'All rights reserved to Josef & Lidor',
    'language': 'Language',
    'yes': 'Yes',
    'no': 'No',
    'areYouSureExit': 'Are you sure you want to quit this game?',
    'areYouSureNewGame': 'Are you sure you want to start a new game?',
    'didNotChooseAnswer': "You didn't choose an answer",
    'typeYourAnswer': 'Type your answer',
    'true': 'True',
    'false': 'False',
    'correct': 'Correct!',
    'wrong': 'Wrong',
    'correctAnswerWas': 'The answer was: {answer}',
    'gameOver': 'Game over',
    'newHighScore': 'New high score!',
    'youCanDoBetter': 'You can do better...',
    'correctAnswers': 'Correct answers',
    'wrongAnswers': 'Wrong answers',
    'totalScore': 'Total score',
    'music': 'Music',
    'player2Name': "Second player's name",
    'passDevice': 'Pass the device',
    'ready': "I'm ready",
    'draw': "It's a draw!",
    'noQuestions': 'No questions available for this level',
    'date': 'Date',
    'score': 'Score',
    'welcome': 'Welcome {name}',
    'questionOf': 'Question {n} of {total}',
    'turnOf': "{name}'s turn",
    'wins': '{name} wins!',
    'errEmpty': 'Please fill in all fields',
    'errNumericName': "User name can't be a number",
    'errShortPassword': 'Password must be at least {n} characters',
    'errMismatch': "Passwords don't match",
    'errTaken': 'User name already exists',
    'errCredentials': 'User name or password is incorrect',
  };

  static const _he = {
    'appTitle': 'טריוויה',
    'userName': 'שם משתמש',
    'password': 'סיסמה',
    'confirmPassword': 'אימות סיסמה',
    'logIn': 'היכנס',
    'logOut': 'התנתק',
    'signUp': 'הירשם',
    'signUpTitle': 'הרשמה',
    'noAccount': 'אין לך חשבון? הירשם',
    'signUpSuccess': 'החשבון נוצר. אנא היכנס.',
    'back': 'חזרה',
    'save': 'שמור',
    'editProfile': 'עריכת פרופיל',
    'profileUpdated': 'הפרופיל עודכן',
    'singlePlayer': 'שחקן יחיד',
    'oneVsOne': '1 נגד 1',
    'highScores': 'טבלת שיאים',
    'top5': '5 התוצאות הטובות ביותר',
    'noScoresYet': 'אין עדיין תוצאות',
    'chooseLevel': 'בחר רמה',
    'random': 'אקראי',
    'howManyQuestions': 'בחר כמות שאלות',
    'startGame': 'התחל משחק',
    'bestScore': 'התוצאה הגבוהה ביותר שלך:',
    'points': 'נקודות',
    'level': 'רמה',
    'ok': 'אישור',
    'next': 'הבא',
    'finish': 'סיום',
    'exit': 'יציאה',
    'newGame': 'משחק חדש',
    'about': 'אודות',
    'aboutText': 'כל הזכויות שמורות ליוסף ולידור',
    'language': 'שפה',
    'yes': 'כן',
    'no': 'לא',
    'areYouSureExit': 'אתה בטוח שברצונך לצאת מהמשחק?',
    'areYouSureNewGame': 'אתה בטוח שברצונך להתחיל משחק חדש?',
    'didNotChooseAnswer': 'לא בחרת תשובה',
    'typeYourAnswer': 'הקלד את תשובתך',
    'true': 'נכון',
    'false': 'לא נכון',
    'correct': 'נכון!',
    'wrong': 'טעות',
    'correctAnswerWas': 'התשובה הנכונה: {answer}',
    'gameOver': 'סוף משחק!',
    'newHighScore': 'קבעת שיא חדש!',
    'youCanDoBetter': 'אתה מסוגל ליותר...',
    'correctAnswers': 'תשובות נכונות',
    'wrongAnswers': 'טעויות',
    'totalScore': 'התוצאה הסופית',
    'music': 'מוזיקה',
    'player2Name': 'שם השחקן השני',
    'passDevice': 'העבר את המכשיר',
    'ready': 'אני מוכן',
    'draw': 'תיקו!',
    'noQuestions': 'אין שאלות זמינות לרמה זו',
    'date': 'תאריך',
    'score': 'ניקוד',
    'welcome': 'ברוך הבא {name}',
    'questionOf': 'שאלה {n} מתוך {total}',
    'turnOf': 'התור של {name}',
    'wins': '{name} ניצח!',
    'errEmpty': 'אנא מלא את כל השדות',
    'errNumericName': 'שם משתמש לא יכול להיות מספר',
    'errShortPassword': 'הסיסמה חייבת להכיל לפחות {n} תווים',
    'errMismatch': 'הסיסמאות אינן תואמות',
    'errTaken': 'שם המשתמש כבר קיים',
    'errCredentials': 'שם משתמש או סיסמה שגויים',
  };
}
