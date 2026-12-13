/// A device the user scanned and saved on the phone.
class DeviceModel {
  const DeviceModel({required this.id, required this.name, this.ip = ''});

  final String id;
  final String name;

  /// Last known IP on the home network; refreshed by discovery when it changes.
  final String ip;

  factory DeviceModel.fromJson(Map<String, dynamic> json) => DeviceModel(
        id: (json['id'] ?? '').toString().trim().toUpperCase(),
        name: (json['name'] ?? '').toString().trim(),
        ip: (json['ip'] ?? '').toString().trim(),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'ip': ip};

  DeviceModel copyWith({String? name, String? ip}) =>
      DeviceModel(id: id, name: name ?? this.name, ip: ip ?? this.ip);
}
