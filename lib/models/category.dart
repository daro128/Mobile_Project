enum CategoryType { income, expense }

class Category {
  String id;
  String name;
  CategoryType type;

  Category({required this.id, required this.name, required this.type});
}
