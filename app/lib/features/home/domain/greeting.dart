enum GreetingPeriod { morning, afternoon, evening, night }

/// [local] is the selected port’s wall-clock time, or the phone’s when unknown.
GreetingPeriod greetingFor(DateTime local) => switch (local.hour) {
  >= 5 && < 12 => GreetingPeriod.morning,
  >= 12 && < 17 => GreetingPeriod.afternoon,
  >= 17 && < 21 => GreetingPeriod.evening,
  _ => GreetingPeriod.night,
};
