import '../../domain/entities/auth_user.dart';
import '../models/auth/auth_user_model.dart';

extension AuthUserModelX on AuthUserModel {
  AuthUser toEntity() =>
      AuthUser(id: id, name: name, phone: phone, email: email);
}

extension AuthUserEntityX on AuthUser {
  AuthUserModel toModel() =>
      AuthUserModel(id: id, name: name, phone: phone, email: email);
}
