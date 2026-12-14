/// User preferences persisted as one JSON document.
class Settings {
  const Settings({
    this.sound = true,
    this.haptics = true,
    this.darkMode = false,
    this.highlightSame = true,
  });

  final bool sound;
  final bool haptics;
  final bool darkMode;
  final bool highlightSame;

  Settings copyWith({
    bool? sound,
    bool? haptics,
    bool? darkMode,
    bool? highlightSame,
  }) {
    return Settings(
      sound: sound ?? this.sound,
      haptics: haptics ?? this.haptics,
      darkMode: darkMode ?? this.darkMode,
      highlightSame: highlightSame ?? this.highlightSame,
    );
  }

  Map<String, dynamic> toJson() => {
        'sound': sound,
        'haptics': haptics,
        'darkMode': darkMode,
        'highlightSame': highlightSame,
      };

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      sound: json['sound'] as bool? ?? true,
      haptics: json['haptics'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
      highlightSame: json['highlightSame'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Settings &&
        other.sound == sound &&
        other.haptics == haptics &&
        other.darkMode == darkMode &&
        other.highlightSame == highlightSame;
  }

  @override
  int get hashCode => Object.hash(sound, haptics, darkMode, highlightSame);
}
