/// 应用异常基类
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);
  
  @override
  String toString() => message;
}

/// 数据异常
class DataException extends AppException {
  const DataException(super.message);
}

/// 网络异常
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// 认证异常
class AuthException extends AppException {
  const AuthException(super.message);
}

/// 验证异常
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// 未找到异常
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}








