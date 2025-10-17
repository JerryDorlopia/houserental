import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../../data/models/user_model.dart';
import '../../core/database/hive_database.dart';

class AuthRepository {
  final String _resendApiKey = 're_WAtt4qzW_6GZbAJq3pKTuR5AcWj511U9X';
  final String _resendBaseUrl = 'https://api.resend.com';

  // Use your verified domain
  final String _fromEmail = 'HouseRental <no-reply@mail.nimbamarkets.com>';

  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String userType,
  }) async {
    final existingUser = _getUserByEmail(email);
    if (existingUser != null) {
      throw Exception('User with this email already exists');
    }

    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      userType: userType,
      password: password,
      createdAt: DateTime.now(),
    );

    await HiveDatabase.usersBox.put(user.id, user);
    return user;
  }

  String generateOTP() {
    Random random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  Future<void> sendOTP(String email) async {
    try {
      final otp = generateOTP();
      final otpData = {
        'otp': otp,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'email': email,
      };
      
      await HiveDatabase.authBox.put('otp_$email', otpData);
      
      print('🚀 Sending OTP to: $email');
      print('📧 From: $_fromEmail');
      
      final response = await http.post(
        Uri.parse('$_resendBaseUrl/emails'),
        headers: {
          'Authorization': 'Bearer $_resendApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'from': _fromEmail,
          'to': [email],
          'subject': 'Your OTP Code - House Rental App',
          'html': _buildOTPEmailTemplate(otp),
        }),
      );

      if (response.statusCode == 200) {
        print('✅ OTP sent successfully to $email');
      } else {
        print('❌ Failed to send OTP: ${response.statusCode} - ${response.body}');
        // Still throw error but the OTP is stored for verification
        throw Exception('Failed to send OTP. Please try again.');
      }
    } catch (e) {
      print('❌ Error sending OTP: $e');
      // Don't delete OTP data - it's still valid for verification
      throw Exception('Failed to send OTP. Please check your connection and try again.');
    }
  }

  Future<void> sendPasswordResetOTP(String email) async {
    try {
      final user = _getUserByEmail(email);
      if (user == null) {
        throw Exception('No account found with this email address');
      }

      final otp = generateOTP();
      final otpData = {
        'otp': otp,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'email': email,
        'purpose': 'password_reset',
      };
      
      await HiveDatabase.authBox.put('otp_$email', otpData);
      
      final response = await http.post(
        Uri.parse('$_resendBaseUrl/emails'),
        headers: {
          'Authorization': 'Bearer $_resendApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'from': _fromEmail,
          'to': [email],
          'subject': 'Password Reset - House Rental App',
          'html': _buildPasswordResetEmailTemplate(otp),
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Password reset OTP sent successfully to $email');
      } else {
        print('❌ Failed to send password reset OTP: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to send password reset OTP. Please try again.');
      }
    } catch (e) {
      print('❌ Error sending password reset OTP: $e');
      throw Exception('Failed to send password reset OTP. Please check your connection and try again.');
    }
  }

  Future<bool> verifyOTP(String email, String otp) async {
    try {
      final otpData = HiveDatabase.authBox.get('otp_$email');
      
      if (otpData == null) {
        print('❌ No OTP found for email: $email');
        return false;
      }

      final storedOTP = otpData['otp'] as String?;
      final createdAt = otpData['createdAt'] as int?;
      
      if (storedOTP == null || createdAt == null) {
        print('❌ Invalid OTP data format');
        return false;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final tenMinutesInMillis = 10 * 60 * 1000;
      
      if (now - createdAt > tenMinutesInMillis) {
        print('❌ OTP expired for email: $email');
        await HiveDatabase.authBox.delete('otp_$email');
        return false;
      }

      print('✅ Stored OTP: $storedOTP, Entered OTP: $otp');

      if (storedOTP == otp) {
        await HiveDatabase.authBox.delete('otp_$email');
        
        final user = _getUserByEmail(email);
        if (user != null) {
          user.isEmailVerified = true;
          user.updatedAt = DateTime.now();
          await HiveDatabase.usersBox.put(user.id, user);
          print('✅ Email verified successfully for: $email');
        }
        
        return true;
      } else {
        print('❌ OTP mismatch for email: $email');
        return false;
      }
    } catch (e) {
      print('❌ Error verifying OTP: $e');
      return false;
    }
  }

  Future<UserModel?> signIn(String email, String password) async {
    final user = _getUserByEmail(email);
    
    if (user == null) {
      throw Exception('No account found with this email address');
    }

    if (user.password != password) {
      throw Exception('Invalid password');
    }

    if (!user.isEmailVerified) {
      throw Exception('Please verify your email address before signing in');
    }

    await HiveDatabase.authBox.put('current_user', user.id);
    return user;
  }

  Future<void> signOut() async {
    await HiveDatabase.authBox.delete('current_user');
  }

  Future<UserModel?> getCurrentUser() async {
    final userId = HiveDatabase.authBox.get('current_user');
    if (userId != null) {
      return HiveDatabase.usersBox.get(userId);
    }
    return null;
  }

  Future<void> resetPassword(String email, String newPassword) async {
    final user = _getUserByEmail(email);
    
    if (user == null) {
      throw Exception('No account found with this email address');
    }

    user.password = newPassword;
    user.updatedAt = DateTime.now();
    await HiveDatabase.usersBox.put(user.id, user);
  }

  UserModel? _getUserByEmail(String email) {
    try {
      return HiveDatabase.usersBox.values.cast<UserModel?>().firstWhere(
        (user) => user?.email == email,
        orElse: () => null,
      );
    } catch (e) {
      return null;
    }
  }

  void cleanupExpiredOTPs() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final tenMinutesInMillis = 10 * 60 * 1000;
    
    final keysToRemove = <String>[];
    
    for (var key in HiveDatabase.authBox.keys) {
      if (key.startsWith('otp_')) {
        final otpData = HiveDatabase.authBox.get(key);
        if (otpData != null && otpData['createdAt'] != null) {
          final createdAt = otpData['createdAt'] as int;
          if (now - createdAt > tenMinutesInMillis) {
            keysToRemove.add(key);
          }
        }
      }
    }
    
    for (var key in keysToRemove) {
      HiveDatabase.authBox.delete(key);
    }
  }

  // Email templates (keep your existing ones)
  String _buildOTPEmailTemplate(String otp) {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
            .container { max-width: 600px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
            .header { text-align: center; color: #2196F3; margin-bottom: 20px; }
            .otp-code { font-size: 32px; font-weight: bold; text-align: center; color: #2196F3; margin: 30px 0; padding: 15px; background-color: #f8f9fa; border-radius: 8px; letter-spacing: 5px; }
            .footer { text-align: center; color: #666; font-size: 12px; margin-top: 30px; border-top: 1px solid #eee; padding-top: 20px; }
            .info-text { color: #666; line-height: 1.6; margin: 15px 0; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1 class="header">🏠 House Rental App</h1>
            <h2>Email Verification Code</h2>
            <p class="info-text">Hello,</p>
            <p class="info-text">Please use the following OTP code to complete your email verification:</p>
            <div class="otp-code">$otp</div>
            <p class="info-text">This code will expire in 10 minutes.</p>
            <p class="info-text">If you didn't request this code, please ignore this email.</p>
            <div class="footer">
                <p>&copy; 2024 House Rental App. All rights reserved.</p>
                <p>Sent via mail.nimbamarkets.com</p>
            </div>
        </div>
    </body>
    </html>
    ''';
  }

  String _buildPasswordResetEmailTemplate(String otp) {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
            .container { max-width: 600px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
            .header { text-align: center; color: #2196F3; margin-bottom: 20px; }
            .otp-code { font-size: 32px; font-weight: bold; text-align: center; color: #2196F3; margin: 30px 0; padding: 15px; background-color: #f8f9fa; border-radius: 8px; letter-spacing: 5px; }
            .footer { text-align: center; color: #666; font-size: 12px; margin-top: 30px; border-top: 1px solid #eee; padding-top: 20px; }
            .info-text { color: #666; line-height: 1.6; margin: 15px 0; }
            .warning { background-color: #fff3cd; border: 1px solid #ffeaa7; border-radius: 5px; padding: 15px; margin: 20px 0; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1 class="header">🏠 House Rental App</h1>
            <h2>Password Reset Code</h2>
            <p class="info-text">Hello,</p>
            <p class="info-text">We received a request to reset your password. Use the following OTP code to proceed:</p>
            <div class="otp-code">$otp</div>
            <div class="warning">
                <p><strong>Important:</strong> This code will expire in 10 minutes.</p>
            </div>
            <p class="info-text">If you didn't request a password reset, please ignore this email and your account will remain secure.</p>
            <div class="footer">
                <p>&copy; 2024 House Rental App. All rights reserved.</p>
                <p>Sent via mail.nimbamarkets.com</p>
            </div>
        </div>
    </body>
    </html>
    ''';
  }
}