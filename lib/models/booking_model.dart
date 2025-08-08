
class BookingModel {
  final int? bookingId;
  final String? guestFullName;
  final String? guestEmail;
  final String? checkIn;
  final String? checkOut;
  final int? adults;
  final int? children;
  final int? totalGuest;
  String? confirmationCode;
  final String? roomType;
  final String? status;
  final int? roomId;


  BookingModel({
    this.bookingId,
    this.guestFullName,
    this.guestEmail,
    this.checkIn,
    this.checkOut,
    this.adults,
    this.children,
    this.totalGuest,
    this.confirmationCode,
    this.roomType,
    this.status,
    this.roomId,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: json['bookingId'],
      guestFullName: json['guestFullName'],
      guestEmail: json['guestEmail'],
      checkIn: json['checkIn'],
      checkOut: json['checkOut'],
      adults: json['adults'],
      children: json['children'],
      totalGuest: json['totalGuest'],
      confirmationCode: json['confirmationCode'],
      roomType: json['roomType'],
      status: json['status'],
      roomId: json['roomId'],

    );
  }
}
