class WeatherData {
  final String type;
  final String location;
  final String temperature;
  final String condition;
  final String date;
  final String time;

  WeatherData({
    required this.type,
    required this.location,
    required this.temperature,
    required this.condition,
    required this.date,
    required this.time,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      type: json['type'] ?? '',
      location: json['location'] ?? '',
      temperature: json['temperature'] ?? '',
      condition: json['condition'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
    );
  }

  bool get isCurrent => type == 'current';
  bool get isForecast => type == 'hourly_forecast';
}
