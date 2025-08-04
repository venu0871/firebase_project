class StatusModel {
  String? docId;
  String? imageUrl;
  String? title;
  String? message;

  StatusModel({this.docId, this.imageUrl, this.title, this.message});

  toMap() {
    Map<String, dynamic> map = Map();
    map['docId'] = docId;
    map['imageUrl'] = imageUrl;
    map['title'] = title;
    map['message'] = message;
    return map;
  }
}
