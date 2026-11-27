import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// DTO автора с вложенными объектами address и company
@JsonSerializable(checked: true, explicitToJson: true)
class UserModel {
  final int id;
  final String name;
  final String username;
  final String? email;
  final String? phone;
  final String? website;
  final AddressModel? address;
  final CompanyModel? company;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.phone,
    this.website,
    this.address,
    this.company,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}

@JsonSerializable(checked: true)
class AddressModel {
  final String? street;
  final String? city;

  const AddressModel({this.street, this.city});

  factory AddressModel.fromJson(Map<String, dynamic> json) => _$AddressModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddressModelToJson(this);
}

@JsonSerializable(checked: true)
class CompanyModel {
  final String name;

  const CompanyModel({required this.name});

  factory CompanyModel.fromJson(Map<String, dynamic> json) => _$CompanyModelFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyModelToJson(this);
}
