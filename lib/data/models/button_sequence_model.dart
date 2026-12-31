class ButtonSequenceModel {
  const ButtonSequenceModel({
    required this.id,
    required this.name,
    this.nextButton = 'right_shoulder', // RB
    this.prevButton = 'left_shoulder',  // LB
    this.keys = const ['1', '2', '3', '4'],
  });

  final String id;
  final String name;
  final String nextButton;
  final String prevButton;
  final List<String> keys;

  factory ButtonSequenceModel.fromJson(Map<String, dynamic> json) {
    return ButtonSequenceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Secuencia',
      nextButton: (json['nextButton'] as String?)?.trim().toLowerCase() ??
          'right_shoulder',
      prevButton: (json['prevButton'] as String?)?.trim().toLowerCase() ??
          'left_shoulder',
      keys: (json['keys'] as List<dynamic>?)
              ?.map((e) => e.toString().trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nextButton': nextButton,
    'prevButton': prevButton,
    'keys': keys,
  };
}