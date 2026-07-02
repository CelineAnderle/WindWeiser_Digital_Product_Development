import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/windparks_models.dart';

class LocalWindparksState {
  const LocalWindparksState({
    this.savedParkIds = const [],
    this.recentParkIds = const [],
    this.isLoaded = false,
  });

  final List<String> savedParkIds;
  final List<String> recentParkIds;
  final bool isLoaded;

  bool isSaved(String parkId) => savedParkIds.contains(parkId);

  LocalWindparksState copyWith({
    List<String>? savedParkIds,
    List<String>? recentParkIds,
    bool? isLoaded,
  }) {
    return LocalWindparksState(
      savedParkIds: savedParkIds ?? this.savedParkIds,
      recentParkIds: recentParkIds ?? this.recentParkIds,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class WindparksLocalStore extends StateNotifier<LocalWindparksState> {
  WindparksLocalStore() : super(const LocalWindparksState()) {
    _load();
  }

  static const _savedKey = 'windparks.saved.ids.v1';
  static const _recentKey = 'windparks.recent.ids.v1';

  final Completer<void> _readyCompleter = Completer<void>();
  SharedPreferences? _prefs;

  Future<void> get ready => _readyCompleter.future;

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    state = LocalWindparksState(
      savedParkIds: List<String>.from(
        _prefs!.getStringList(_savedKey) ?? const [],
      ),
      recentParkIds: List<String>.from(
        _prefs!.getStringList(_recentKey) ?? const [],
      ),
      isLoaded: true,
    );
    if (!_readyCompleter.isCompleted) {
      _readyCompleter.complete();
    }
  }

  Future<void> toggleSaved(WindparkSummary park) async {
    await ready;
    final next = List<String>.from(state.savedParkIds);
    if (next.contains(park.id)) {
      next.remove(park.id);
    } else {
      next.remove(park.id);
      next.insert(0, park.id);
    }

    state = state.copyWith(savedParkIds: next);
    await _prefs!.setStringList(_savedKey, next);
  }

  Future<void> recordViewed(WindparkSummary park) async {
    await ready;
    final next = List<String>.from(state.recentParkIds)..remove(park.id);
    next.insert(0, park.id);
    if (next.length > 5) {
      next.removeRange(5, next.length);
    }

    state = state.copyWith(recentParkIds: next);
    await _prefs!.setStringList(_recentKey, next);
  }
}
