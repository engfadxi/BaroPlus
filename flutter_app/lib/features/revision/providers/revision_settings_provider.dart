import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/revision_repository.dart';

class RevisionSettingsState {
  final String defaultMode;
  final int sessionLengthMins;
  final String defaultDifficulty;
  final bool smartReminders;
  final double aiNudgeFrequency; // 0.0 = Low, 0.5 = Med, 1.0 = High
  final int dailyGoalMins;
  final bool textToSpeech;
  final bool highContrastMode;

  const RevisionSettingsState({
    this.defaultMode = 'Study',
    this.sessionLengthMins = 20,
    this.defaultDifficulty = 'Intermediate',
    this.smartReminders = true,
    this.aiNudgeFrequency = 1.0,
    this.dailyGoalMins = 45,
    this.textToSpeech = false,
    this.highContrastMode = false,
  });

  RevisionSettingsState copyWith({
    String? defaultMode,
    int? sessionLengthMins,
    String? defaultDifficulty,
    bool? smartReminders,
    double? aiNudgeFrequency,
    int? dailyGoalMins,
    bool? textToSpeech,
    bool? highContrastMode,
  }) {
    return RevisionSettingsState(
      defaultMode: defaultMode ?? this.defaultMode,
      sessionLengthMins: sessionLengthMins ?? this.sessionLengthMins,
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      smartReminders: smartReminders ?? this.smartReminders,
      aiNudgeFrequency: aiNudgeFrequency ?? this.aiNudgeFrequency,
      dailyGoalMins: dailyGoalMins ?? this.dailyGoalMins,
      textToSpeech: textToSpeech ?? this.textToSpeech,
      highContrastMode: highContrastMode ?? this.highContrastMode,
    );
  }
}

class RevisionSettingsNotifier extends StateNotifier<RevisionSettingsState> {
  final RevisionRepository _repository;

  RevisionSettingsNotifier(this._repository) : super(const RevisionSettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final data = await _repository.getRevisionSettings();
    if (data.isNotEmpty) {
      state = state.copyWith(
        defaultMode: data['default_mode'] as String?,
        sessionLengthMins: data['session_length_mins'] as int?,
        defaultDifficulty: data['default_difficulty'] as String?,
        smartReminders: data['smart_reminders'] as bool?,
        aiNudgeFrequency: (data['ai_nudge_frequency'] as num?)?.toDouble(),
        dailyGoalMins: data['daily_goal_mins'] as int?,
        textToSpeech: data['enable_tts'] as bool?,
        highContrastMode: data['high_contrast_mode'] as bool?,
      );
    }
  }

  void _saveSettings() {
    _repository.updateRevisionSettings({
      'default_mode': state.defaultMode,
      'session_length_mins': state.sessionLengthMins,
      'default_difficulty': state.defaultDifficulty,
      'smart_reminders': state.smartReminders,
      'ai_nudge_frequency': state.aiNudgeFrequency,
      'daily_goal_mins': state.dailyGoalMins,
      'enable_tts': state.textToSpeech,
      'high_contrast_mode': state.highContrastMode,
    });
  }

  void updateDefaultMode(String mode) {
    state = state.copyWith(defaultMode: mode);
    _saveSettings();
  }

  void updateSessionLength(int mins) {
    state = state.copyWith(sessionLengthMins: mins);
    _saveSettings();
  }

  void updateDefaultDifficulty(String difficulty) {
    state = state.copyWith(defaultDifficulty: difficulty);
    _saveSettings();
  }

  void toggleSmartReminders(bool value) {
    state = state.copyWith(smartReminders: value);
    _saveSettings();
  }

  void updateAiNudgeFrequency(double freq) {
    state = state.copyWith(aiNudgeFrequency: freq);
    _saveSettings();
  }

  void updateDailyGoal(int mins) {
    if (mins >= 5 && mins <= 240) {
      state = state.copyWith(dailyGoalMins: mins);
      _saveSettings();
    }
  }

  void toggleTextToSpeech(bool value) {
    state = state.copyWith(textToSpeech: value);
    _saveSettings();
  }

  void toggleHighContrastMode(bool value) {
    state = state.copyWith(highContrastMode: value);
    _saveSettings();
  }

  void clearCachedQuestions() {
    // Mock logic for clearing cache
  }
}

final revisionRepositoryProvider = Provider((ref) => RevisionRepository());

final revisionSettingsProvider =
    StateNotifierProvider<RevisionSettingsNotifier, RevisionSettingsState>(
  (ref) => RevisionSettingsNotifier(ref.watch(revisionRepositoryProvider)),
);
