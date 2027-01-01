import 'package:pad_bind/data/models/entry_trigger_model.dart';

import '../../presentation/contracts/mapper_view_model.dart';
import 'button_sequence_model.dart';

/// Modelo serializable para guardar/cargar un perfil completo en JSON.
class ControllerProfileModel {
  const ControllerProfileModel({
    required this.id,
    required this.name,
    this.schemaVersion = 1,
    this.rightStickMode = RightStickMode.mouse,
    this.mouseSensitivity = 42.0,
    this.isPrecisionModeEnabled = false,
    this.precisionTriggerKey = 'alt',
    this.precisionSensitivity = 5.0,
    this.isHidHideEnabled = false,
    this.quickSwitchKey = '',
    this.bindings = const [],
    this.updatedAt,
    this.activeProfileQuickKey = '',
    this.sequences = const [],
    this.entryTrigger,
  });

  final String id;
  final String name;
  final int schemaVersion;
  final RightStickMode rightStickMode;
  final double mouseSensitivity;
  final bool isPrecisionModeEnabled;
  final String precisionTriggerKey;
  final double precisionSensitivity;
  final bool isHidHideEnabled;
  final String quickSwitchKey;
  final List<BindingRowItem> bindings;
  final String? updatedAt;
  final String activeProfileQuickKey;
  final List<ButtonSequenceModel> sequences;
  final EntryTriggerModel? entryTrigger;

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
      isPrecisionModeEnabled: json['isPrecisionModeEnabled'] as bool? ?? false,
      precisionTriggerKey: (json['precisionTriggerKey'] as String?)?.trim().toLowerCase() ?? 'alt',
      precisionSensitivity: (json['precisionSensitivity'] as num?)?.toDouble() ?? 5.0,
      isHidHideEnabled: json['isHidHideEnabled'] as bool? ?? false,
      quickSwitchKey: (json['quickSwitchKey'] as String?)?.trim().toLowerCase() ?? '',
      activeProfileQuickKey: (json['activeProfileQuickKey'] as String?)?.trim().toLowerCase() ?? '',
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
      sequences: (json['sequences'] as List<dynamic>?)
          ?.map((e) => ButtonSequenceModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
      entryTrigger: json['entryTrigger'] is Map<String, dynamic>
        ? EntryTriggerModel.fromJson(json['entryTrigger'] as Map<String, dynamic>)
        : null,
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
      'isPrecisionModeEnabled': isPrecisionModeEnabled,
      'precisionTriggerKey': precisionTriggerKey,
      'precisionSensitivity': precisionSensitivity,
      'isHidHideEnabled': isHidHideEnabled,
      'quickSwitchKey': quickSwitchKey,
      'activeProfileQuickKey': activeProfileQuickKey,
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
      'sequences': sequences.map((s) => s.toJson()).toList(),
      if (entryTrigger != null) 'entryTrigger': entryTrigger!.toJson(),
    };
  }
}