class CreateProfileAddressRequest {
  const CreateProfileAddressRequest({
    required this.title,
    required this.city,
    required this.street,
    required this.apartment,
    required this.entrance,
    required this.floor,
    required this.recipientName,
    required this.phone,
    required this.comment,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  final String title;
  final String city;
  final String street;
  final String apartment;
  final String entrance;
  final String floor;
  final String recipientName;
  final String phone;
  final String comment;
  final String country;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'city': city,
      'street': street,
      'apartment': apartment,
      'entrance': entrance,
      'floor': floor,
      'recipient_name': recipientName,
      'phone': phone,
      'comment': comment,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
