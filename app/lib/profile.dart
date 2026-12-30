import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Progress through Academy, Puzzle and Campaign.
// ponytail: one JSON blob in shared_preferences; moves to SQLite with stats
// and replays in phase 9.
class Profile {
  const Profile({
    this.lessons = const {},
    this.puzzles = const {},
    this.campaign = const {},
  });

  /// Lesson ids completed.
  final Set<String> lessons;

  /// Per "kind/level": next seed, solved, attempts.
  final Map<String, ({int next, int solved, int tried})> puzzles;

  /// Best final rank per campaign stage index.
  final Map<int, int> campaign;

  ({int next, int solved, int tried}) puzzleStats(
    PuzzleKind k,
    PuzzleLevel l,
  ) => puzzles['${k.name}/${l.name}'] ?? (next: 0, solved: 0, tried: 0);

  Map<String, Object?> toJson() => {
    'lessons': lessons.toList(),
    'puzzles': {
      for (final e in puzzles.entries)
        e.key: [e.value.next, e.value.solved, e.value.tried],
    },
    'campaign': {for (final e in campaign.entries) '${e.key}': e.value},
  };

  factory Profile.fromJson(Map<String, Object?> j) => Profile(
    lessons: {...(j['lessons'] as List? ?? const []).cast<String>()},
    puzzles: {
      for (final e in (j['puzzles'] as Map? ?? const {}).entries)
        e.key as String: (
          next: (e.value as List)[0] as int,
          solved: (e.value as List)[1] as int,
          tried: (e.value as List)[2] as int,
        ),
    },
    campaign: {
      for (final e in (j['campaign'] as Map? ?? const {}).entries)
        int.parse(e.key as String): e.value as int,
    },
  );
}

class ProfileController extends Notifier<Profile> {
  static final _prefs = SharedPreferencesAsync();
  static const _key = 'profile';

  @override
  Profile build() {
    _load();
    return const Profile();
  }

  Future<void> _load() async {
    final raw = await _prefs.getString(_key);
    if (raw != null) {
      state = Profile.fromJson(jsonDecode(raw) as Map<String, Object?>);
    }
  }

  void _set(Profile p) {
    state = p;
    _prefs.setString(_key, jsonEncode(p.toJson()));
  }

  void lessonDone(String id) => _set(
    Profile(
      lessons: {...state.lessons, id},
      puzzles: state.puzzles,
      campaign: state.campaign,
    ),
  );

  /// Counts one answered puzzle and moves on to the next seed.
  void puzzleAnswered(PuzzleKind k, PuzzleLevel l, {required bool solved}) {
    final s = state.puzzleStats(k, l);
    _set(
      Profile(
        lessons: state.lessons,
        puzzles: {
          ...state.puzzles,
          '${k.name}/${l.name}': (
            next: s.next + 1,
            solved: s.solved + (solved ? 1 : 0),
            tried: s.tried + 1,
          ),
        },
        campaign: state.campaign,
      ),
    );
  }

  void stagePlayed(int stage, int rank) {
    final best = state.campaign[stage];
    if (best != null && best <= rank) return;
    _set(
      Profile(
        lessons: state.lessons,
        puzzles: state.puzzles,
        campaign: {...state.campaign, stage: rank},
      ),
    );
  }
}

final profileProvider = NotifierProvider<ProfileController, Profile>(
  ProfileController.new,
);
