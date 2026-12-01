class Budget {
  String id;
  String categoryId;
  double limit;
  int month;
  int year;

  Budget({
    required this.id,
    required this.categoryId,
    required this.limit,
    required this.month,
    required this.year,
  });
}
