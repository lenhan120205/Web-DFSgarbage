class BinData {
  final String id;
  final String name;
  final String location;
  final String zone;
  final double lat;
  final double lng;
  final String status; // 'normal', 'warning', 'critical'
  final int fill;
  final double temp;
  final int co2;
  final double metan;
  final double humidity;
  final String lastUpdate;
  final double posLeft;
  final double posTop;

  const BinData({
    required this.id,
    required this.name,
    this.location = '',
    this.zone = '',
    this.lat = 0,
    this.lng = 0,
    required this.status,
    required this.fill,
    required this.temp,
    this.co2 = 0,
    this.metan = 0,
    this.humidity = 0,
    this.lastUpdate = '',
    this.posLeft = 0,
    this.posTop = 0,
  });

  BinData copyWith({
    String? id,
    String? name,
    String? location,
    String? zone,
    double? lat,
    double? lng,
    String? status,
    int? fill,
    double? temp,
    int? co2,
    double? metan,
    double? humidity,
    String? lastUpdate,
    double? posLeft,
    double? posTop,
  }) {
    return BinData(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      zone: zone ?? this.zone,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      status: status ?? this.status,
      fill: fill ?? this.fill,
      temp: temp ?? this.temp,
      co2: co2 ?? this.co2,
      metan: metan ?? this.metan,
      humidity: humidity ?? this.humidity,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      posLeft: posLeft ?? this.posLeft,
      posTop: posTop ?? this.posTop,
    );
  }
}

class StatItem {
  final String label;
  final String value;
  final String subtext;
  final String color; // 'normal', 'warning', 'critical'

  const StatItem({
    required this.label,
    required this.value,
    required this.subtext,
    required this.color,
  });
}

class ChartPoint {
  final String time;
  final double temp;
  final int co2;
  final double metan;

  const ChartPoint({
    required this.time,
    required this.temp,
    required this.co2,
    this.metan = 0,
  });
}
