class EarthquakeModel {
  final String? type;
  final EarthquakeMetadata? metadata;
  final List<EarthquakeFeature>? features;

  EarthquakeModel({
    this.type,
    this.metadata,
    this.features,
  });

  factory EarthquakeModel.fromJson(Map<String, dynamic> json) {
    return EarthquakeModel(
      type: json['type'] as String?,
      metadata: json['metadata'] != null
          ? EarthquakeMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
          : null,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => EarthquakeFeature.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'metadata': metadata?.toJson(),
      'features': features?.map((e) => e.toJson()).toList(),
    };
  }
}

class EarthquakeMetadata {
  final int? generated;
  final String? url;
  final String? title;
  final int? status;
  final String? api;
  final int? count;

  EarthquakeMetadata({
    this.generated,
    this.url,
    this.title,
    this.status,
    this.api,
    this.count,
  });

  factory EarthquakeMetadata.fromJson(Map<String, dynamic> json) {
    return EarthquakeMetadata(
      generated: json['generated'] as int?,
      url: json['url'] as String?,
      title: json['title'] as String?,
      status: json['status'] as int?,
      api: json['api'] as String?,
      count: json['count'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'generated': generated,
      'url': url,
      'title': title,
      'status': status,
      'api': api,
      'count': count,
    };
  }
}

class EarthquakeFeature {
  final String? type;
  final EarthquakeProperties? properties;
  final EarthquakeGeometry? geometry;
  final String? id;

  EarthquakeFeature({
    this.type,
    this.properties,
    this.geometry,
    this.id,
  });

  // Helpers for easier data access
  double get magnitude => properties?.mag?.toDouble() ?? 0.0;
  String get place => properties?.place ?? 'Unknown Location';
  int get timeMs => properties?.time ?? 0;
  DateTime get time => DateTime.fromMillisecondsSinceEpoch(timeMs);
  
  double get longitude => (geometry?.coordinates != null && geometry!.coordinates!.isNotEmpty)
      ? geometry!.coordinates![0].toDouble()
      : 0.0;
  
  double get latitude => (geometry?.coordinates != null && geometry!.coordinates!.length > 1)
      ? geometry!.coordinates![1].toDouble()
      : 0.0;
  
  double get depth => (geometry?.coordinates != null && geometry!.coordinates!.length > 2)
      ? geometry!.coordinates![2].toDouble()
      : 0.0;

  bool get hasTsunami => (properties?.tsunami ?? 0) == 1;
  String get riskLevel {
    final mag = magnitude;
    if (mag < 3.0) return 'Minor';
    if (mag < 4.5) return 'Light';
    if (mag < 6.0) return 'Moderate';
    if (mag < 7.0) return 'Strong';
    return 'Extreme';
  }

  factory EarthquakeFeature.fromJson(Map<String, dynamic> json) {
    return EarthquakeFeature(
      type: json['type'] as String?,
      properties: json['properties'] != null
          ? EarthquakeProperties.fromJson(json['properties'] as Map<String, dynamic>)
          : null,
      geometry: json['geometry'] != null
          ? EarthquakeGeometry.fromJson(json['geometry'] as Map<String, dynamic>)
          : null,
      id: json['id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'properties': properties?.toJson(),
      'geometry': geometry?.toJson(),
      'id': id,
    };
  }
}

class EarthquakeProperties {
  final num? mag;
  final String? place;
  final int? time;
  final int? updated;
  final int? tz;
  final String? url;
  final String? detail;
  final int? felt;
  final num? cdi;
  final num? mmi;
  final String? alert;
  final String? status;
  final int? tsunami;
  final int? sig;
  final String? net;
  final String? code;
  final String? ids;
  final String? sources;
  final String? types;
  final int? nst;
  final num? dmin;
  final num? rms;
  final int? gap;
  final String? magType;
  final String? type;
  final String? title;

  EarthquakeProperties({
    this.mag,
    this.place,
    this.time,
    this.updated,
    this.tz,
    this.url,
    this.detail,
    this.felt,
    this.cdi,
    this.mmi,
    this.alert,
    this.status,
    this.tsunami,
    this.sig,
    this.net,
    this.code,
    this.ids,
    this.sources,
    this.types,
    this.nst,
    this.dmin,
    this.rms,
    this.gap,
    this.magType,
    this.type,
    this.title,
  });

  factory EarthquakeProperties.fromJson(Map<String, dynamic> json) {
    return EarthquakeProperties(
      mag: json['mag'] as num?,
      place: json['place'] as String?,
      time: json['time'] as int?,
      updated: json['updated'] as int?,
      tz: json['tz'] as int?,
      url: json['url'] as String?,
      detail: json['detail'] as String?,
      felt: json['felt'] as int?,
      cdi: json['cdi'] as num?,
      mmi: json['mmi'] as num?,
      alert: json['alert'] as String?,
      status: json['status'] as String?,
      tsunami: json['tsunami'] as int?,
      sig: json['sig'] as int?,
      net: json['net'] as String?,
      code: json['code'] as String?,
      ids: json['ids'] as String?,
      sources: json['sources'] as String?,
      types: json['types'] as String?,
      nst: json['nst'] as int?,
      dmin: json['dmin'] as num?,
      rms: json['rms'] as num?,
      gap: json['gap'] as int?,
      magType: json['magType'] as String?,
      type: json['type'] as String?,
      title: json['title'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mag': mag,
      'place': place,
      'time': time,
      'updated': updated,
      'tz': tz,
      'url': url,
      'detail': detail,
      'felt': felt,
      'cdi': cdi,
      'mmi': mmi,
      'alert': alert,
      'status': status,
      'tsunami': tsunami,
      'sig': sig,
      'net': net,
      'code': code,
      'ids': ids,
      'sources': sources,
      'types': types,
      'nst': nst,
      'dmin': dmin,
      'rms': rms,
      'gap': gap,
      'magType': magType,
      'type': type,
      'title': title,
    };
  }
}

class EarthquakeGeometry {
  final String? type;
  final List<dynamic>? coordinates;

  EarthquakeGeometry({
    this.type,
    this.coordinates,
  });

  factory EarthquakeGeometry.fromJson(Map<String, dynamic> json) {
    return EarthquakeGeometry(
      type: json['type'] as String?,
      coordinates: json['coordinates'] as List<dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,
    };
  }
}
