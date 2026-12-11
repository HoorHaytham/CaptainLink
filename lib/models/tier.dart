/// Coach subscription tiers (SPEC §7). Clients are always free.
/// No real payments in the course version: the tier is just a field.
enum Tier {
  free(3),
  pro(15),
  studio(40),
  unlimited(null);

  const Tier(this.maxClients);

  /// Max ACTIVE clients; null = no limit.
  /// Must match tierLimit() in firestore.rules (the server enforces it).
  final int? maxClients;

  /// Pro and above: AI summaries, assessments, packages (SPEC §7).
  /// Must match isPaid() in firestore.rules.
  bool get isPaid => this != Tier.free;

  bool hasRoomFor(int activeClients) =>
      maxClients == null || activeClients < maxClients!;

  static Tier fromName(String? name) =>
      Tier.values.asNameMap()[name] ?? Tier.free;
}
