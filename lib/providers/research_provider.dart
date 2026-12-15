import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/article.dart';
import '../services/prefs_service.dart';
import '../services/research_api.dart';

/// The coach's Research tab (decided Dec 15): newest papers from PubMed.
/// Shows the cached list at once, then swaps in the fresh one. If the
/// network fails, the cached list stays and [failed] says so.
class ResearchProvider extends ChangeNotifier {
  ResearchProvider(this._api, this._prefs) {
    final cached = _prefs.cachedResearch;
    if (cached != null) {
      _items = [
        for (final m in json.decode(cached) as List)
          Article.fromMap(m as Map<String, dynamic>),
      ];
    }
    refresh();
  }

  final ResearchApi _api;
  final PrefsService _prefs;

  List<Article> _items = const [];
  bool _loading = false;
  bool _failed = false;

  List<Article> get items => _items;
  bool get loading => _loading;
  bool get failed => _failed;

  Future<void> refresh() async {
    _loading = true;
    _failed = false;
    notifyListeners();
    try {
      _items = await _api.latest();
      await _prefs.saveResearch(
        json.encode([for (final a in _items) a.toMap()]),
      );
    } catch (_) {
      _failed = true; // keep whatever we had
    }
    _loading = false;
    notifyListeners();
  }
}
