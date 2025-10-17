import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailJSService {
  // Replace these with your ACTUAL credentials from EmailJS dashboard
  static const String _serviceId = 'service_otp_verification'; // Your Service ID
  static const String _templateId = 'template_otp_verification'; // Your Template ID
  static const String _publicKey = 'D04ynQlwfUSMiyHVW'; // Your Public Key
  
  static const String _baseUrl = 'https://api.emailjs.com/api/v1.0/email/send';

  Future<void> sendOTP(String email, String otp) async {
    try {
      print('🚀 Sending OTP via EmailJS...');
      print('📧 To: $email');
      print('🔢 OTP: $otp');
      print('🆔 Service: $_serviceId, Template: $_templateId');

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'user_email': email,
            'otp_code': otp,
            'app_name': 'House Rental App',
            'current_year': DateTime.now().year.toString(),
          }
        }),
      );

      print('📨 Response Status: ${response.statusCode}');
      print('📨 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ OTP email sent successfully to $email');
      } else {
        final error = jsonDecode(response.body);
        print('❌ EmailJS Error: $error');
        throw Exception('Failed to send OTP: ${error['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      print('❌ Exception in sendOTP: $e');
      throw Exception('Failed to send OTP: ${e.toString()}');
    }
  }

  Future<void> sendPasswordResetOTP(String email, String otp) async {
    await sendOTP(email, otp); // You can use same template or create a separate one
  }
}