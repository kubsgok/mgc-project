// Health thresholds
const double kHealthCap = 100;
const double kHealthFloor = 5;
const double kHealthGainPerDose = 10;
const double kHealthDecayPerMiss = 15;
const double kHappyThreshold = 70;
const double kSadThreshold = 40;

// Default starting health for new users
const double kDefaultHealth = 80;

// Notification nudge offset in minutes
const int kNudgeOffsetMinutes = 90;

// Nudge notification ID offset to avoid collision with primary
const int kNudgeIdOffset = 1_000_000;

// Max medications during onboarding
const int kMaxMedications = 3;

// Pet name max length
const int kPetNameMaxLength = 20;

// Time slot window boundaries (24h format)
// Morning:   08:00 – 12:59
// Afternoon: 13:00 – 17:59
// Evening:   18:00 – 20:59
// Night:     21:00 – 07:59 next day

class TimeSlotHours {
  static const int morningStart = 8;
  static const int afternoonStart = 13;
  static const int eveningStart = 18;
  static const int nightStart = 21;
  static const int nightEndHour = 8; // exclusive, i.e. 07:59
}

// Rive state machine constants
const String kRiveStateMachineName = 'PetStateMachine';
const String kRiveHealthInputName = 'healthLevel';
const String kRiveHappyTriggerName = 'happyTrigger';
