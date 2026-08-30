import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OidcLoginScreen extends StatefulWidget {
  const OidcLoginScreen({super.key});

  @override
  State<OidcLoginScreen> createState() => _OidcLoginScreenState();
}

class _OidcLoginScreenState extends State<OidcLoginScreen> {
  final FlutterAppAuth _appAuth = FlutterAppAuth();
  bool _isLoading = false;

  final String _clientId = 'YOUR_CLIENT_ID_HERE'; 
  final String _redirectUrl = 'com.example.frontendapp://login-callback';
  
  // เปลี่ยนกลับเป็น 10.0.2.2
  final String _authorizationEndpoint = 'http://10.0.2.2:8000/openid/authorize/';
  final String _tokenEndpoint = 'http://10.0.2.2:8000/openid/token/';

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
          scopes: ['openid', 'profile', 'email'],
          allowInsecureConnections: true, 
        ),
      );

      if (result != null) {
        final accessToken = result.accessToken;
        final refreshToken = result.refreshToken;

        final prefs = await SharedPreferences.getInstance();
        if (accessToken != null) await prefs.setString('access_token', accessToken);
        if (refreshToken != null) await prefs.setString('refresh_token', refreshToken);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OIDC Login สำเร็จ!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาดในการล็อกอิน OIDC: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OIDC Login (Frontend 2)')),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: _loginWithOIDC,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(250, 50),
                ),
                child: const Text('Login with Backend2 (OIDC)'),
              ),
      ),
    );
  }
}