/// Рослина. Належить одній ділянці (plotId).
class Plant {
  Plant({
    required this.id,
    required this.name,
    required this.plotId,
    this.type = '',
    this.plantedDate,
    this.notes = '',
  });

  final String id;
  String name;
  String plotId;
  String type;
  DateTime? plantedDate;
  String notes;
}
