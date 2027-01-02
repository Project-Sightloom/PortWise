/// Minutes before the departure for the ship; zero is "leave now".
const reminderOffsets = [60, 30, 15, 0];

typedef Reminder = ({int minutesBefore, DateTime at});

/// When to set off: the deadline less the safety buffer and the journey back.
DateTime departureFor(DateTime allAboard, int buffer, int returnMinutes) =>
    allAboard.subtract(Duration(minutes: buffer + returnMinutes));

/// The reminders still ahead of [now].
List<Reminder> returnReminders(DateTime departure, DateTime now) => [
  for (final offset in reminderOffsets)
    if (departure.subtract(Duration(minutes: offset)) case final at
        when at.isAfter(now))
      (minutesBefore: offset, at: at),
];
