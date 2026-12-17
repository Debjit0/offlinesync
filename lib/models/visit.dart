class Visit {
  final String id, shop, outcome, note;
  final String? photoPath;
  final DateTime time;
  final int attempts;
  final bool synced;

  Visit(Map<String, Object?> row)
    : id = row['id'] as String,
      shop = row['shop'] as String,
      outcome = row['outcome'] as String,
      note = row['note'] as String,
      photoPath = row['photoPath'] as String?,
      time = DateTime.fromMillisecondsSinceEpoch(row['visited'] as int),
      attempts = row['attempts'] as int,
      synced = row['synced'] != null;
}
