class EntryTriggerModel {
  const EntryTriggerModel({
    this.isEnabled = false,
    this.targetKey = 'mouse_left', // Ej: mouse_left, mouse_right, space, south...
    this.requiredCount = 3,
    this.windowMs = 600,
  });

  final bool isEnabled;
  final String targetKey;
  final int requiredCount;
  final int windowMs;

  factory EntryTriggerModel.fromJson(Map<String, dynamic> json) {
    return EntryTriggerModel(
      isEnabled: json['isEnabled'] as bool? ?? false,
      targetKey:
          (json['targetKey'] as String?)?.trim().toLowerCase() ?? 'mouse_left',
      requiredCount: (json['requiredCount'] as num?)?.toInt() ?? 3,
      windowMs: (json['windowMs'] as num?)?.toInt() ?? 600,
    );
  }

  Map<String, dynamic> toJson() => {
        'isEnabled': isEnabled,
        'targetKey': targetKey,
        'requiredCount': requiredCount,
        'windowMs': windowMs,
      };
}