const String kDefaultName = '';
const String kLegacyDefaultName = 'InlitX';
const String kDefaultHandle = 'you';

class Profile {
  Profile({
    this.name = kDefaultName,
    this.gender = 'female',
    int age = 28,
    int? born,
    this.birthday,
    this.heightCm = 175,
    this.weightKg = 75,
    this.activity = 1.55,
    this.weeklyGoal = 4,
    this.photo = '',
    this.handle = '',
    this.badge = 'blue',
    this.banner = '',
    this.since,
    String? bodyVariant,
    List<String>? medals,
  }) : born = birthday?.year ?? born ?? DateTime.now().year - age,
       bodyVariant =
           bodyVariant ??
           (gender == 'female'
               ? 'a'
               : gender == 'male'
               ? 'c'
               : 'b'),
       medals = medals ?? [];

  String name;
  String gender;
  String bodyVariant;
  int born;
  DateTime? birthday;
  int get age {
    final now = DateTime.now();
    final date = birthday;
    if (date == null) return now.year - born;
    final before = now.month < date.month || (now.month == date.month && now.day < date.day);
    return now.year - date.year - (before ? 1 : 0);
  }

  set age(int value) {
    final date = birthday;
    if (date == null) {
      born = DateTime.now().year - value;
      return;
    }
    final year = date.year + age - value;
    final lastDay = DateTime(year, date.month + 1, 0).day;
    setBirthday(DateTime(year, date.month, date.day > lastDay ? lastDay : date.day));
  }

  void setBirthday(DateTime value) {
    birthday = DateTime(value.year, value.month, value.day);
    born = value.year;
  }

  DateTime get birthdayOrGuess {
    if (birthday case final date?) return date;
    final now = DateTime.now();
    final lastDay = DateTime(born, now.month + 1, 0).day;
    return DateTime(born, now.month, now.day > lastDay ? lastDay : now.day);
  }

  double heightCm;
  double weightKg;
  double activity;
  int weeklyGoal;
  String photo;
  String handle;
  String badge;
  String banner;
  DateTime? since;
  List<String> medals;

  Map<String, dynamic> toJson() => {
    'name': name,
    'gender': gender,
    if (gender == 'male' || gender == 'female') 'sex': gender,
    'bodyVariant': bodyVariant,
    'age': age,
    'born': born,
    if (birthday != null) 'bday': birthday!.toIso8601String().substring(0, 10),
    'h': heightCm,
    'w': weightKg,
    'act': activity,
    'goal': weeklyGoal,
    if (photo.isNotEmpty) 'photo': photo,
    if (handle.isNotEmpty) 'handle': handle,
    'badge': badge,
    if (banner.isNotEmpty) 'banner': banner,
    if (since != null) 'since': since!.toIso8601String(),
    if (medals.isNotEmpty) 'medals': medals,
  };
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    name: (j['name'] as String?) ?? kDefaultName,
    // Read the former persistence key so existing backups continue to work.
    gender: switch ((j['gender'] ?? j['sex']) as String? ?? 'female') {
      'neither' => 'none',
      'other' => 'none',
      'both' => 'both',
      'none' => 'none',
      'male' => 'male',
      'female' => 'female',
      _ => 'female',
    },
    bodyVariant: j['bodyVariant'] as String?,
    age: (j['age'] as num?)?.toInt() ?? 28,
    born: (j['born'] as num?)?.toInt(),
    birthday: DateTime.tryParse((j['bday'] as String?) ?? ''),
    heightCm: (j['h'] as num?)?.toDouble() ?? 175,
    weightKg: (j['w'] as num?)?.toDouble() ?? 75,
    activity: (j['act'] as num?)?.toDouble() ?? 1.55,
    weeklyGoal: (j['goal'] as num?)?.toInt() ?? 4,
    photo: (j['photo'] as String?) ?? '',
    handle: (j['handle'] as String?) ?? '',
    badge: (j['badge'] as String?) ?? 'blue',
    banner: (j['banner'] as String?) ?? '',
    since: DateTime.tryParse((j['since'] as String?) ?? ''),
    medals: [for (final m in (j['medals'] as List?) ?? const []) '$m'],
  );
}
