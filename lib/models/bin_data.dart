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
  final double soilMoisture;
  final int wormCount;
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
    this.soilMoisture = 0,
    this.wormCount = 0,
    this.lastUpdate = '',
    this.posLeft = 0,
    this.posTop = 0,
  });

  factory BinData.fromMap(Map<String, dynamic> map, {String? fallbackId}) {
    return BinData(
      id: _asString(map['id']) ?? fallbackId ?? 'BIN-UNKNOWN',
      name:
          _asString(map['name']) ??
          _asString(map['location']) ??
          fallbackId ??
          'Unknown bin',
      location: _asString(map['location']) ?? _asString(map['name']) ?? '',
      zone: _asString(map['zone']) ?? _asString(map['area']) ?? '',
      lat: _asDouble(map['lat'] ?? map['latitude']),
      lng: _asDouble(map['lng'] ?? map['longitude']),
      status: _asString(map['status']) ?? 'normal',
      fill: _asInt(map['fill'] ?? map['fillLevel'] ?? map['level']),
      temp: _asDouble(map['temp'] ?? map['temperature']),
      co2: _asInt(map['co2'] ?? map['co2ppm']),
      metan: _asDouble(map['metan'] ?? map['methane'] ?? map['ch4']),
      humidity: _asDouble(map['humidity']),
      soilMoisture: _asDouble(map['soil_moisture'] ?? map['soilMoisture']),
      wormCount: _asInt(map['worm_count'] ?? map['wormCount']),
      lastUpdate:
          _asString(
            map['lastUpdate'] ?? map['updatedAt'] ?? map['timestamp'],
          ) ??
          '',
      posLeft: _asDouble(map['posLeft']),
      posTop: _asDouble(map['posTop']),
    );
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    return value.toString();
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.round();
    return int.tryParse(value.toString()) ?? fallback;
  }

  static double _asDouble(dynamic value, {double fallback = 0}) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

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
    double? soilMoisture,
    int? wormCount,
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
      soilMoisture: soilMoisture ?? this.soilMoisture,
      wormCount: wormCount ?? this.wormCount,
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
