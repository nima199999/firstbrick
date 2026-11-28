class ActivityTimesCache {
  final Map<String, int> times;
  final int? fetchedAt;

  const ActivityTimesCache({required this.times, this.fetchedAt});
}
