import '../../presentation/contracts/mapper_view_model.dart';

/// Modelo serializable para guardar/cargar un perfil completo en JSON.
class ControllerProfileModel {
  const ControllerProfileModel({
    required this.id,
    required this.name,
    this.schemaVersion = 1,
    this.rightStickMode = RightStickMode.mouse,
    this.mouseSensitivity = 42.0,
    this.isHidHideEnabled = false,
    this.bindings = const [],
    this.updatedAt,
  });

  final String id;
  final String name;
  final int schemaVersion;
  final RightStickMode rightStickMode;
  final double mouseSensitivity;
  final bool isHidHideEnabled;
  final List<BindingRowItem> bindings;
  final String? updatedAt;

  factory ControllerProfileModel.fromJson(Map<String, dynamic> json) {
    final rawBindings = json['bindings'] as List<dynamic>? ?? const [];
    final stickModeStr = json['rightStickMode'] as String? ?? 'mouse';

    return ControllerProfileModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Sin nombre',
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      rightStickMode: stickModeStr == 'mappable'
          ? RightStickMode.mappable
          : RightStickMode.mouse,
      mouseSensitivity: json['mouseSensitivity'] as double? ?? 42.0,
      isHidHideEnabled: json['isHidHideEnabled'] as bool? ?? false,
      updatedAt: json['updatedAt'] as String?,
      bindings: rawBindings.map((item) {
        final map = item as Map<String, dynamic>;
        return BindingRowItem(
          id: map['id'] as String? ?? '',
          sourceLabel: map['sourceLabel'] as String? ?? '',
          targetLabel: map['targetLabel'] as String? ?? '',
          isGamepadRemap: map['isGamepadRemap'] as bool? ?? false,
        );
      }).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'id': id,
      'name': name,
      'rightStickMode': rightStickMode == RightStickMode.mappable
          ? 'mappable'
          : 'mouse',
      'mouseSensitivity': mouseSensitivity,
      'isHidHideEnabled': isHidHideEnabled,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'bindings': bindings
          .map(
            (b) => {
              'id': b.id,
              'sourceLabel': b.sourceLabel,
              'targetLabel': b.targetLabel,
              'isGamepadRemap': b.isGamepadRemap,
            },
          )
          .toList(),
    };
  }
}