import 'profile_address.dart';

class CreateProfileAddressResult {
  const CreateProfileAddressResult({
    required this.address,
    required this.message,
  });

  final ProfileAddress address;
  final String message;

  factory CreateProfileAddressResult.fromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    return CreateProfileAddressResult(
      address: ProfileAddress.fromJson(
        data is Map<String, dynamic> ? data : const {},
      ),
      message: (json['message'] ?? '').toString().trim(),
    );
  }
}
