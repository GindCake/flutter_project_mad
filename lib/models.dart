enum BinType {
  PAPER, GLASS, PLASTIC, ORGANIC, BATTERY, E_WASTE
}

class RecyclingBin {
  final String id;
  final BinType type;
  final double latitude;
  final double longitude;
  final String address;

  RecyclingBin({
    required this.id,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

class CampusData {
  static final List<RecyclingBin> exampleBins = [
    RecyclingBin(id: "1", type: BinType.PLASTIC, latitude: 40.4523, longitude: -3.7261, address: "ETSI Informática - Main Entrance"),
    RecyclingBin(id: "2", type: BinType.PAPER, latitude: 40.4518, longitude: -3.7265, address: "ETSI Informática - South Wing"),
    RecyclingBin(id: "3", type: BinType.ORGANIC, latitude: 40.4520, longitude: -3.7255, address: "ETSI Informática - Side Garden"),
    RecyclingBin(id: "4", type: BinType.GLASS, latitude: 40.4528, longitude: -3.7268, address: "ETSI Informática - Parking North"),
    RecyclingBin(id: "5", type: BinType.GLASS, latitude: 40.4528, longitude: -3.7258, address: "Near Teleco Entrance"),
    RecyclingBin(id: "6", type: BinType.BATTERY, latitude: 40.4525, longitude: -3.7260, address: "Teleco Lab Area"),
    RecyclingBin(id: "7", type: BinType.PAPER, latitude: 40.4532, longitude: -3.7250, address: "Teleco Library Entrance"),
    RecyclingBin(id: "8", type: BinType.PLASTIC, latitude: 40.4535, longitude: -3.7262, address: "Teleco Courtyard"),
    RecyclingBin(id: "9", type: BinType.ORGANIC, latitude: 40.4530, longitude: -3.7270, address: "Campus Cafeteria"),
    RecyclingBin(id: "10", type: BinType.BATTERY, latitude: 40.4515, longitude: -3.7275, address: "Maintenance Building"),
    RecyclingBin(id: "11", type: BinType.PLASTIC, latitude: 40.4510, longitude: -3.7260, address: "Bus Stop Entrance"),
    RecyclingBin(id: "12", type: BinType.PAPER, latitude: 40.4540, longitude: -3.7255, address: "Sports Area Entrance"),
  ];
}

class UserTier {
  final String name;
  final String discount;
  final int minPoints;
  final int maxPoints;
  final int levelNumber;

  UserTier({
    required this.name,
    required this.discount,
    required this.minPoints,
    required this.maxPoints,
    required this.levelNumber,
  });
}

class LocationEntity {
  final int? id;
  final double latitude;
  final double longitude;
  final double altitude;
  final String timestamp;
  final String userId;

  LocationEntity({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.timestamp,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'timestamp': timestamp,
      'userId': userId,
    };
  }

  factory LocationEntity.fromMap(Map<String, dynamic> map) {
    return LocationEntity(
      id: map['id'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      altitude: map['altitude'],
      timestamp: map['timestamp'],
      userId: map['userId'],
    );
  }
}

class LoginEvent {
  final int? id;
  final String timestamp;
  final double latitude;
  final double longitude;
  final String userId;
  final String email;

  LoginEvent({
    this.id,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.userId,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp,
      'latitude': latitude,
      'longitude': longitude,
      'userId': userId,
      'email': email,
    };
  }

  factory LoginEvent.fromMap(Map<String, dynamic> map) {
    return LoginEvent(
      id: map['id'],
      timestamp: map['timestamp'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      userId: map['userId'],
      email: map['email'],
    );
  }
}

class WeatherResponse {
  final MainWeather main;
  final List<WeatherDescription> weather;
  final Clouds clouds;
  final Wind wind;
  final String name;
  final int dt;

  WeatherResponse({
    required this.main,
    required this.weather,
    required this.clouds,
    required this.wind,
    required this.name,
    required this.dt,
  });

  factory WeatherResponse.fromJson(Map<String, dynamic> json) {
    return WeatherResponse(
      main: MainWeather.fromJson(json['main']),
      weather: (json['weather'] as List).map((i) => WeatherDescription.fromJson(i)).toList(),
      clouds: Clouds.fromJson(json['clouds']),
      wind: Wind.fromJson(json['wind']),
      name: json['name'],
      dt: json['dt'],
    );
  }
}

class MainWeather {
  final double temp;
  final int humidity;

  MainWeather({required this.temp, required this.humidity});

  factory MainWeather.fromJson(Map<String, dynamic> json) {
    return MainWeather(
      temp: json['temp'].toDouble(),
      humidity: json['humidity'],
    );
  }
}

class WeatherDescription {
  final String description;
  final String icon;

  WeatherDescription({required this.description, required this.icon});

  factory WeatherDescription.fromJson(Map<String, dynamic> json) {
    return WeatherDescription(
      description: json['description'],
      icon: json['icon'],
    );
  }
}

class Clouds {
  final int all;

  Clouds({required this.all});

  factory Clouds.fromJson(Map<String, dynamic> json) {
    return Clouds(all: json['all']);
  }
}

class Wind {
  final double speed;

  Wind({required this.speed});

  factory Wind.fromJson(Map<String, dynamic> json) {
    return Wind(speed: json['speed'].toDouble());
  }
}

class ForecastResponse {
  final List<ForecastItem> list;
  final City city;

  ForecastResponse({required this.list, required this.city});

  factory ForecastResponse.fromJson(Map<String, dynamic> json) {
    return ForecastResponse(
      list: (json['list'] as List).map((i) => ForecastItem.fromJson(i)).toList(),
      city: City.fromJson(json['city']),
    );
  }
}

class ForecastItem {
  final int dt;
  final MainWeather main;
  final List<WeatherDescription> weather;
  final Clouds clouds;
  final Wind wind;
  final String dtTxt;

  ForecastItem({
    required this.dt,
    required this.main,
    required this.weather,
    required this.clouds,
    required this.wind,
    required this.dtTxt,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    return ForecastItem(
      dt: json['dt'],
      main: MainWeather.fromJson(json['main']),
      weather: (json['weather'] as List).map((i) => WeatherDescription.fromJson(i)).toList(),
      clouds: Clouds.fromJson(json['clouds']),
      wind: Wind.fromJson(json['wind']),
      dtTxt: json['dt_txt'],
    );
  }
}

class City {
  final String name;

  City({required this.name});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(name: json['name']);
  }
}
