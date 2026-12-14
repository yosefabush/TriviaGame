import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';

/// Loads the question bank.
///
/// The original game read `tblquestion` / `tblanswer` from a remote MySQL
/// server with credentials hard-coded in the client. The bank now ships as a
/// JSON asset; swap this class for a network-backed one if questions need to
/// be edited without releasing a new build.
class QuestionRepository {
  QuestionRepository({AssetBundle? bundle, this.path = 'assets/data/questions.json'})
      : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String path;
  List<Question>? _cache;

  Future<List<Question>> loadAll() async {
    return _cache ??= parse(await _bundle.loadString(path));
  }

  static List<Question> parse(String source) {
    final list = jsonDecode(source) as List;
    return [for (final item in list) Question.fromJson(item as Map<String, dynamic>)];
  }
}
