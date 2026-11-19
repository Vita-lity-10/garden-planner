/// Садова ділянка.
class Plot {
  Plot({
    required this.id,
    required this.name,
    this.type = '',
    this.area,
    this.description = '',
  });

  final String id;
  String name;
  String type;
  double? area; // м², необов’язково
  String description;
}
