// To parse this JSON data, do
//
//     final userData = userDataFromJson(jsonString);

import 'dart:convert';

UserData userDataFromJson(String str) => UserData.fromJson(json.decode(str));

String userDataToJson(UserData data) => json.encode(data.toJson());

class UserData {
  String? message;
  bool? status;
  String? token;
  LoginDetails? loginDetails;

  UserData({this.message, this.status, this.token, this.loginDetails});

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    message: json["message"],
    status: json["status"],
    token: json["token"],
    loginDetails: json["LoginDetails"] == null
        ? null
        : LoginDetails.fromJson(json["LoginDetails"]),
  );

  Map<String, dynamic> toJson() => {
    "message": message,
    "status": status,
    "token": token,
    "LoginDetails": loginDetails?.toJson(),
  };
}

class LoginDetails {
  String? id;
  int? userId;
  String? password;
  String? salt;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? expense;
  int? income;

  LoginDetails({
    this.id,
    this.userId,
    this.password,
    this.salt,
    this.createdAt,
    this.updatedAt,
    this.expense,
    this.income,
  });

  factory LoginDetails.fromJson(Map<String, dynamic> json) => LoginDetails(
    id: json["_id"],
    userId: json["userId"],
    password: json["password"],
    salt: json["salt"],
    createdAt: json["createdAt"] == null
        ? null
        : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null
        ? null
        : DateTime.parse(json["updatedAt"]),
    expense: json["expense"],
    income: json["income"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "userId": userId,
    "password": password,
    "salt": salt,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "expense": expense,
    "income": income,
  };
}
