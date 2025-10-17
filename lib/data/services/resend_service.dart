import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class ResendService {
  static const String _apiKey = 're_WAtt4qzW_6GZbAJq3pKTuR5AcWj511U9X';
  static const String _baseUrl = 'https://api.resend.com';
  
  // Store OTPs temporarily (in production, use a database)
  static final Map<String, String> _otpStorage = {};
  
  // Generate a 6-digit OTP
  String _generateOTP() {
    Random random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }
  
  // Send OTP email
  Future<bool> sendOTPEmail(String email) async {
    try {
      final otp = _generateOTP();
      _otpStorage[email] = otp; // Store OTP for verification
      
      final response = await http.post(
        Uri.parse('$_baseUrl/emails'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'from': 'HouseRental <onboarding@resend.dev>',
          'to': [email],
          'subject': 'Your OTP Code - House Rental App',
          'html': '''
            <!DOCTYPE html>
            <html>
            <head>
                <style>
                    body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
                    .container { max-width: 600px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; }
                    .header { text-align: center; color: #2196F3; }
                    .otp-code { font-size: 32px; font-weight: bold; text-align: center; color: #2196F3; margin: 20px 0; }
                    .footer { text-align: center; color: #666; font-size: 12px; margin-top: 20px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <h1 class="header">House Rental App</h1>
                    <h2>Email Verification Code</h2>
                    <p>Hello,</p>
                    <p>Please use the following OTP code to complete your verification:</p>
                    <div class="otp-code">$otp</div>
                    <p>This code will expire in 10 minutes.</p>
                    <p>If you didn't request this code, please ignore this email.</p>
                    <div class="footer">
                        <p>&copy; 2024 House Rental App. All rights reserved.</p>
                    </div>
                </div>
            </body>
            </html>
          ''',
        }),
      );
      
      if (response.statusCode == 200) {
        print('OTP sent successfully to $email');
        return true;
      } else {
        print('Failed to send OTP: ${response.statusCode} - ${response.body}');
        _otpStorage.remove(email); // Remove invalid OTP
        return false;
      }
    } catch (e) {
      print('Error sending OTP: $e');
      _otpStorage.remove(email); // Remove invalid OTP
      return false;
    }
  }
  
  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email, String otp) async {
    try {
      _otpStorage[email] = otp; // Store OTP for verification
      
      final response = await http.post(
        Uri.parse('$_baseUrl/emails'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'from': 'HouseRental <onboarding@resend.dev>',
          'to': [email],
          'subject': 'Password Reset - House Rental App',
          'html': '''
            <!DOCTYPE html>
            <html>
            <head>
                <style>
                    body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
                    .container { max-width: 600px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; }
                    .header { text-align: center; color: #2196F3; }
                    .otp-code { font-size: 32px; font-weight: bold; text-align: center; color: #2196F3; margin: 20px 0; }
                    .footer { text-align: center; color: #666; font-size: 12px; margin-top: 20px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <h1 class="header">House Rental App</h1>
                    <h2>Password Reset Code</h2>
                    <p>Hello,</p>
                    <p>We received a request to reset your password. Use the following OTP code:</p>
                    <div class="otp-code">$otp</div>
                    <p>This code will expire in 10 minutes.</p>
                    <p>If you didn't request a password reset, please ignore this email.</p>
                    <div class="footer">
                        <p>&copy; 2024 House Rental App. All rights reserved.</p>
                    </div>
                </div>
            </body>
            </html>
          ''',
        }),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error sending password reset email: $e');
      return false;
    }
  }
  
  // Verify OTP
  bool verifyOTP(String email, String otp) {
    final storedOTP = _otpStorage[email];
    if (storedOTP == otp) {
      _otpStorage.remove(email); // Remove OTP after successful verification
      return true;
    }
    return false;
  }
  
  // Check if OTP exists for email
  bool hasOTP(String email) {
    return _otpStorage.containsKey(email);
  }
  
  // Remove OTP (for cleanup)
  void removeOTP(String email) {
    _otpStorage.remove(email);
  }
}