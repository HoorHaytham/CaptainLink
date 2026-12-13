import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/exercise.dart';
import '../services/exercise_api.dart';
import '../services/prefs_service.dart';

/// The exercise library screen's state (L6 "local cache" pattern):
///
///   open → load cache → show it at once → fetch from the API
///        → replace the list → save the new list to the cache
///
/// So the library opens instantly, and still works with no signal
/// (e.g. in a gym basement), showing what was saved last time.
class LibraryProvider extends ChangeNotifier {
  LibraryProvider(this._api, this._prefs) {
    _reload();
  }

  final ExerciseApi _api;
  final PrefsService _prefs;

  List<Exercise> _items = [];
  String? _next;
  String? _bodyPart; // null = all body parts
  String _query = '';
  bool _loading = false;
  bool _loadingMore = false;
  bool _offline = false; // the last fetch failed
  Timer? _debounce;

  // Each fetch gets a number. If the coach taps "chest" then "back"
  // quickly, the chest answer may arrive LAST; its number is old, so it
  // is ignored instead of replacing the back list.
  int _request = 0;

  List<Exercise> get items => _items;
  String? get bodyPart => _bodyPart;
  String get query => _query;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get offline => _offline;
  bool get hasMore => _next != null;

  // Only plain browsing is cached; search results are not (too many
  // possible words to keep).
  String get _cacheKey => _bodyPart ?? 'all';
  bool get _cacheable => _query.isEmpty;

  void setBodyPart(String? bp) {
    if (bp == _bodyPart) return;
    _bodyPart = bp;
    _reload();
  }

  /// Called on every key press. Waits until typing stops for 400 ms, so
  /// "bench" is 1 request, not 5 (b, be, ben, benc, bench).
  void search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final q = text.trim();
      if (q == _query) return;
      _query = q;
      _reload();
    });
  }

  Future<void> refresh() => _reload();

  /// One exercise's full details by id (steps, muscles, equipment),
  /// for a plan exercise that only stores the id. Asked once per id:
  /// the Future is kept, so reopening the sheet doesn't refetch.
  final Map<String, Future<Exercise>> _details = {};
  Future<Exercise> details(String id) {
    for (final e in _items) {
      if (e.id == id && e.instructions.isNotEmpty) return Future.value(e);
    }
    return _details.putIfAbsent(id, () async {
      try {
        return await _api.fetchOne(id);
      } catch (_) {
        _details.remove(id); // a failure may be retried next time
        rethrow;
      }
    });
  }

  Future<void> _reload() {
    _items = [];
    _next = null;
    if (_cacheable) _readCache();
    notifyListeners();
    return _fetchFirstPage();
  }

  void _readCache() {
    final raw = _prefs.cachedExercises(_cacheKey);
    if (raw == null) return;
    try {
      final saved = json.decode(raw) as Map<String, dynamic>;
      _items = [
        for (final e in saved['items'] as List)
          Exercise.fromJson(e as Map<String, dynamic>),
      ];
      _next = saved['next'] as String?;
    } catch (_) {
      // A broken cache is not worth crashing for: just refetch.
      _items = [];
    }
  }

  Future<void> _fetchFirstPage() async {
    final id = ++_request;
    _loading = true;
    notifyListeners();
    try {
      final page = await _api.fetch(name: _query, bodyPart: _bodyPart);
      if (id != _request) return; // an old answer: ignore it
      _items = page.items;
      _next = page.next;
      _offline = false;
      if (_cacheable) {
        await _prefs.saveExercises(
          _cacheKey,
          json.encode({
            'items': [for (final e in page.items) e.toJson()],
            'next': page.next,
          }),
        );
      }
    } catch (e) {
      // No signal, timeout or server error: keep whatever the cache
      // gave us and let the screen show an "offline" note.
      if (id != _request) return;
      debugPrint('Library fetch failed: $e');
      _offline = true;
    } finally {
      if (id == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Next 25, when the coach scrolls near the end of the grid.
  Future<void> loadMore() async {
    if (_next == null || _loading || _loadingMore) return;
    final id = _request; // same list; a filter change makes this stale
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await _api.fetch(
        name: _query,
        bodyPart: _bodyPart,
        after: _next,
      );
      if (id != _request) return;
      _items = [..._items, ...page.items];
      _next = page.next;
    } catch (e) {
      debugPrint('Library load more failed: $e');
      if (id == _request) _offline = true;
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
