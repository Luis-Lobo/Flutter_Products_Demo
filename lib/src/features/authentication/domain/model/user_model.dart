import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends Equatable {
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'email')
  final String email;

  /// `user`, `manager` or `admin`. The API sends it in the access token only.
  @JsonKey(name: 'role')
  final String? role;

  @JsonKey(name: 'photoUrl')
  final String? photoUrl;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    this.role,
    this.photoUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({String? role}) => UserModel(
        id: id,
        name: name,
        email: email,
        role: role ?? this.role,
        photoUrl: photoUrl,
      );

  @override
  List<Object?> get props => [id, name, email, role, photoUrl];
}
