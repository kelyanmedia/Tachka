class CreateProductInquiryRequest {
  const CreateProductInquiryRequest({
    required this.name,
    required this.phone,
    required this.type,
  });

  final String name;
  final String phone;
  final String type;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'type': type,
    };
  }
}
