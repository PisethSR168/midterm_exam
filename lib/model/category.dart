class Category {
  //fields
  String categoryid;
  String categoryname;
  String description;
  String image;

  //constructor
  Category({
    required this.categoryid,
    required this.categoryname,
    required this.description,
    required this.image,
  });

  factory Category.fromJson(Map<String, dynamic> data) {
    return Category(
        categoryid: data['category_id'].toString(),
        categoryname: data['category_name'],
        description: data['description'],
        image: data['image']);
  }
}
