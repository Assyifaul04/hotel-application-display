class RoomModel {
  final int id;
  final String photo;
  final double roomPrice;
  final String roomType;
  final bool isBooked;

  RoomModel({
    required this.id,
    required this.photo,
    required this.roomPrice,
    required this.roomType,
    required this.isBooked,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'],
      photo: json['photo'],
      roomPrice: json['roomPrice'].toDouble(),
      roomType: json['roomType'],
      isBooked: json['booked'],
    );
  }
}
