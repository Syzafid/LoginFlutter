import 'package:dio/dio.dart';
import '../models/login_response.dart';

class ApiAuth {
  static const String baseUrl = 'https://dummyjson.com/';

  final Dio _dio = Dio();

  LoginResponse? _currentUser;

  LoginResponse? get currentUser => _currentUser;

  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '${baseUrl}auth/login',
        data: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        _currentUser = LoginResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        _dio.options.headers['Authorization'] =
            'Bearer ${_currentUser!.accessToken}';
        return _currentUser!;
      } else {
        throw Exception('Failed to login');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw Exception('Username atau password salah');
      }
      throw Exception('Error login: ${e.message}');
    } catch (e) {
      throw Exception('Error login: $e');
    }
  }

  Future<void> logout() async {
    try {
      _currentUser = null;
      _dio.options.headers.remove('Authorization');
    } catch (e) {
      throw Exception('Error logout: $e');
    }
  }

  bool isLoggedIn() {
    return _currentUser != null;
  }

  LoginResponse? getCurrentUser() {
    return _currentUser;
  }
}
