class UserModel {
  List<Users>? users;

  UserModel({this.users});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      users: json['users'] != null
          ? List<Users>.from(
              json['users'].map((x) => Users.fromJson(x)),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "users": users?.map((x) => x.toJson()).toList(),
    };
  }
}

class Users {
  String? id;
  String? username;
  String? email;
  String? password;
  String? profileImageUrl;
  String? createdAt;
  String? updatedAt;
  String? salt;
  int? v;

  Users({
    this.id,
    this.username,
    this.email,
    this.password,
    this.profileImageUrl,
    this.createdAt,
    this.updatedAt,
    this.salt,
    this.v,
  });

  factory Users.fromJson(Map<String, dynamic> json) {
    return Users(
      id: json['_id'],
      username: json['username'],
      email: json['email'],
      password: json['password'],
      profileImageUrl: json['profileImageUrl'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      salt: json['salt'],
      v: json['__v'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "username": username,
      "email": email,
      "password": password,
      "profileImageUrl": profileImageUrl,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
      "salt": salt,
      "__v": v,
    };
  }
}
