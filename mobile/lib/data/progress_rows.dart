/// Shared storage and backup checks. Older HSK stats may have just two counters.
bool validStatsRow(Object? row) => row is List && row.length >= 2 && row.every((v) => v is num && v.isFinite && v >= 0);

bool validMemoryState(Object? a) =>
    a is List && a.length >= 3 && a.take(3).every((v) => v is num && v.isFinite) && a[0] >= 1 && a[0] <= 10 && a[1] > 0;

bool validMemoryRow(Object? row) =>
    row is Map &&
    validMemoryState(row['w']) &&
    const ['m', 'f', 's'].every((k) => row[k] == null || validMemoryState(row[k]));

bool validReviewRow(Object? row) =>
    row is List &&
    row.length == 5 &&
    row.every((n) => n is num && n.isFinite) &&
    validMemoryState(row) &&
    row[3] >= 0 &&
    row[4] >= 0 &&
    row[4] <= row[3] &&
    row[3] == row[3].toInt() &&
    row[4] == row[4].toInt();

bool validProgressRows(String key, Object? rows) {
  final check = switch (key) {
    'xc_bct' || 'xc_gram' => validReviewRow,
    'mm_stats' => validStatsRow,
    'xc_mem' => validMemoryRow,
    _ => null,
  };
  return check == null || rows is Map && rows.values.every(check);
}
