import '../models/workout.dart';
import 'app_localizations.dart';

/// Helper class to get localized workout data
/// This allows us to keep the Workout model const while providing translations
class LocalizedWorkouts {
  /// Returns workout title based on workout ID and current language
  static String getTitle(String workoutId) {
    switch (workoutId) {
      case 'tabata_classic':
        return tr.tabataClassicTitle;
      case 'hiit_30_30':
        return tr.hiit3030Title;
      case 'hiit_45_15':
        return tr.hiit4515Title;
      case 'quick_burn':
        return tr.quickBurnTitle;
      case 'sprint_intervals':
        return tr.sprintIntervalsTitle;
      case 'cardio_endurance':
        return tr.cardioEnduranceTitle;
      case 'emom_10':
        return tr.emom10Title;
      case 'strength_circuit':
        return tr.strengthCircuitTitle;
      case 'boxing_round':
        return tr.boxingRoundTitle;
      case 'kickboxing_hiit':
        return tr.kickboxingHiitTitle;
      case 'reaction_test':
        return tr.reactionTestTitle;
      case 'stretch_flow':
        return tr.stretchFlowTitle;
      default:
        return workoutId; // Return ID as fallback for custom workouts
    }
  }

  /// Returns workout description based on workout ID and current language
  static String getDescription(String workoutId) {
    switch (workoutId) {
      case 'tabata_classic':
        return tr.tabataClassicDesc;
      case 'hiit_30_30':
        return tr.hiit3030Desc;
      case 'hiit_45_15':
        return tr.hiit4515Desc;
      case 'quick_burn':
        return tr.quickBurnDesc;
      case 'sprint_intervals':
        return tr.sprintIntervalsDesc;
      case 'cardio_endurance':
        return tr.cardioEnduranceDesc;
      case 'emom_10':
        return tr.emom10Desc;
      case 'strength_circuit':
        return tr.strengthCircuitDesc;
      case 'boxing_round':
        return tr.boxingRoundDesc;
      case 'kickboxing_hiit':
        return tr.kickboxingHiitDesc;
      case 'reaction_test':
        return tr.reactionTestDesc;
      case 'stretch_flow':
        return tr.stretchFlowDesc;
      default:
        return ''; // Empty for custom workouts
    }
  }

  /// Returns workout instructions based on workout ID and current language
  static String? getInstructions(String workoutId) {
    switch (workoutId) {
      case 'tabata_classic':
        return tr.tabataClassicInstr;
      case 'hiit_30_30':
        return tr.hiit3030Instr;
      case 'hiit_45_15':
        return tr.hiit4515Instr;
      case 'quick_burn':
        return tr.quickBurnInstr;
      case 'sprint_intervals':
        return tr.sprintIntervalsInstr;
      case 'cardio_endurance':
        return tr.cardioEnduranceInstr;
      case 'emom_10':
        return tr.emom10Instr;
      case 'strength_circuit':
        return tr.strengthCircuitInstr;
      case 'boxing_round':
        return tr.boxingRoundInstr;
      case 'kickboxing_hiit':
        return tr.kickboxingHiitInstr;
      case 'reaction_test':
        return tr.reactionTestInstr;
      case 'stretch_flow':
        return tr.stretchFlowInstr;
      default:
        return null; // Null for custom workouts
    }
  }

  /// Check if workout is a predefined one (has translations)
  static bool isPredefined(String workoutId) {
    const predefinedIds = [
      'tabata_classic',
      'hiit_30_30',
      'hiit_45_15',
      'quick_burn',
      'sprint_intervals',
      'cardio_endurance',
      'emom_10',
      'strength_circuit',
      'boxing_round',
      'kickboxing_hiit',
      'reaction_test',
      'stretch_flow',
    ];
    return predefinedIds.contains(workoutId);
  }

  /// Get localized title for a workout (uses translation if predefined, original otherwise)
  static String getTitleFor(Workout workout) {
    if (isPredefined(workout.id)) {
      return getTitle(workout.id);
    }
    return workout.title;
  }

  /// Get localized description for a workout
  static String getDescriptionFor(Workout workout) {
    if (isPredefined(workout.id)) {
      return getDescription(workout.id);
    }
    return workout.description;
  }

  /// Get localized instructions for a workout
  static String? getInstructionsFor(Workout workout) {
    if (isPredefined(workout.id)) {
      return getInstructions(workout.id);
    }
    return workout.instructions;
  }
}
