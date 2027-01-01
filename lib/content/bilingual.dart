/// A short text in both app languages. Used for catalogue content (creatures,
/// quests, badges...) that would only bloat the ARB files.
class Bi {
  const Bi(this.en, this.tr);

  final String en;
  final String tr;

  String of(String languageCode) => languageCode == 'tr' ? tr : en;
}
