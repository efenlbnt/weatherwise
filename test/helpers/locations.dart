import 'package:weatherwise/features/weather/domain/location.dart';

const istanbul = Location(
  id: 745044,
  name: 'Istanbul',
  latitude: 41.01384,
  longitude: 28.94966,
  country: 'Türkiye',
  admin1: 'Istanbul',
  timezone: 'Europe/Istanbul',
);

const ankara = Location(
  id: 323786,
  name: 'Ankara',
  latitude: 39.91987,
  longitude: 32.85427,
  country: 'Türkiye',
);

const izmir = Location(
  id: 311046,
  name: 'Izmir',
  latitude: 38.41273,
  longitude: 27.13838,
);

/// The device's own position, as the location service reports it.
const devicePosition = Location(
  id: Location.currentLocationId,
  name: '',
  latitude: 40.18,
  longitude: 29.06,
);
