/// A finite number from a service, or null.
double? numberFrom(Object? json) =>
    json is num && json.isFinite ? json.toDouble() : null;
