import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OidcLoginScreen extends StatefulWidget {
  @override
  _OidcLoginScreenState createState() => _OidcLoginScreenState();
}

class _OidcLoginScreenState extends State<OidcLoginScreen> {
  final FlutterAppAuth _appAuth = FlutterAppAuth();
  bool _isLoading = false;

  // ตั้งค่าตาม Backend2 ของคุณ
  final String _clientId = 'YOUR_CLIENT_ID';
  final String _redirectUrl = 'com.example.frontendapp://login-callback';
  final String _authorizationEndpoint = 'http://<backend2-host>:8080/auth';
  final String _tokenEndpoint = 'http://<backend2-host>:8080/token';

  Future<void> _loginWithOIDC() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final AuthorizationTokenResponse? result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          serviceConfiguration: AuthorizationServiceConfiguration(
            authorizationEndpoint: _authorizationEndpoint,
            tokenEndpoint: _tokenEndpoint,
          ),
          scopes: ['openid', 'profile', 'email', 'offline_access'], // ระบุ scope ที่ต้องการ
          // ถ้าไม่ได้ใช้ HTTPS บน localhost (เช่น emulator) อาจต้องตั้งค่านี้ใน Android 
          // allowInsecureConnections: true, 
        ),
      );

      if (result != null) {
        // ได้รับ Token กลับมาแล้ว
        final accessToken = result.accessToken;
        final idToken = result.idToken;
        final refreshToken = result.refreshToken;

        // บันทึกลง SharedPreferences เพื่อเก็บไว้ใช้งาน
        final prefs = await SharedPreferences.getInstance();
        if (accessToken != null) await prefs.setString('access_token', accessToken);
        if (refreshToken != null) await prefs.setString('refresh_token', refreshToken);

        print('Login Success! Access Token: $accessToken');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OIDC Login สำเร็จ!')),
        );
      }
    } catch (e) {
      print('OIDC Login Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาดในการล็อกอิน: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('OIDC Login Test')),
      body: Center(
        child: _isLoading
            ? CircularProgressIndicator()
            : ElevatedButton(
                onPressed: _loginWithOIDC,
                child: Text('Login with Backend2 (OIDC)'),
              ),
      ),
    );
  }
}