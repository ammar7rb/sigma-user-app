class CustomerTrackingStage {
  final String label;
  final bool done;
  final bool current;

  const CustomerTrackingStage(this.label, this.done, this.current);

  static List<CustomerTrackingStage> fromJson(dynamic json) {
    if (json is! List) return const [];
    return json.whereType<Map>().map((stage) => CustomerTrackingStage(
      stage['label']?.toString() ?? '',
      stage['done'] == true,
      stage['current'] == true,
    )).toList();
  }
}
