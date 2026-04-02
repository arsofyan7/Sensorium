class MissionModel {
  final String missionId;
  final DateTime startTime;
  final DateTime endTime;
  final List<Map<String, dynamic>> sensorData;
  final String signatureHash;
  bool isSynced;

  MissionModel({
    required this.missionId,
    required this.startTime,
    required this.endTime,
    required this.sensorData,
    required this.signatureHash,
    this.isSynced = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'missionId': missionId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'sensorData': sensorData,
      'signatureHash': signatureHash,
      'isSynced': isSynced,
    };
  }

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    return MissionModel(
      missionId: json['missionId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      sensorData: List<Map<String, dynamic>>.from(json['sensorData'] ?? []),
      signatureHash: json['signatureHash'],
      isSynced: json['isSynced'] ?? false,
    );
  }
}
