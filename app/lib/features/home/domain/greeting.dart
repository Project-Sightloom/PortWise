enum GreetingPeriod { morning, afternoon, evening, night }

/// [local] is the phone's own wall-clock time.
GreetingPeriod greetingFor(DateTime local) => switch (local.hour) {
  >= 5 && < 12 => GreetingPeriod.morning,
  >= 12 && < 17 => GreetingPeriod.afternoon,
  >= 17 && < 21 => GreetingPeriod.evening,
  _ => GreetingPeriod.night,
};
