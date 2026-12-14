/// Coach subscription tiers (SPEC §7). Clients are always free.
/// No real payments in the course version: the tier is just a field.
enum Tier {
  free(3, 0),
  pro(15, 299),
  studio(40, 699),
  unlimited(null, 1199);

  const Tier(this.maxClients, this.priceEgp);

  /// Monthly price in EGP (decided Dec 14). Shown only: no real payments
  /// in the course version, the tier is a field (SPEC §7).
  final int priceEgp;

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
