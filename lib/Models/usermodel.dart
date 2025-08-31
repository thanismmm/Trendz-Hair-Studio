class User {
  final String email;
  final int id;
  final int saloon_id;
  final bool status;
  final String name;
  final String image;
  final String token;
  final String? phone_number;
  final String? saloon_name;
  final String? branch;
  final String? email_verified_at;
  final String? created_at;
  final String? updated_at;
  final int? shop_id;
  final String? shop_code;
  final int? location_id;
  final int? shop_status;
  final int? shop_delete_status;

  User({
    required this.email,
    required this.id,
    required this.token,
    required this.image,
    required this.name,
    required this.saloon_id,
    required this.status,
    this.phone_number,
    this.saloon_name,
    this.branch,
    this.email_verified_at,
    this.created_at,
    this.updated_at,
    this.shop_id,
    this.shop_code,
    this.location_id,
    this.shop_status,
    this.shop_delete_status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final shop = data['shop'] ?? {}; // Handle null shop

    return User(
      email: data['email'] ?? '',
      saloon_id: data['saloon_id'] ?? 0,
      id: data['id'] ?? 0,
      image: data['image'] ?? '',
      token: json['token'] ?? '',
      status: data['status'] == 1,
      name: data['name'] ?? '',
      phone_number: shop['phone_number'],
      saloon_name: shop['name'],
      branch: shop['address'],
      email_verified_at: data['email_verified_at'],
      created_at: data['created_at'],
      updated_at: data['updated_at'],
      shop_id: shop['id'],
      shop_code: shop['code'],
      location_id: shop['location_id'],
      shop_status: shop['status'],
      shop_delete_status: shop['delete_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "email": email,
      "id": id,
      "name": name,
      "token": token,
      "status": status ? 1 : 0,
      "image": image,
      "saloon_id": saloon_id,
      "phone_number": phone_number,
      "saloon_name": saloon_name,
      "branch": branch,
      "email_verified_at": email_verified_at,
      "created_at": created_at,
      "updated_at": updated_at,
      "shop_id": shop_id,
      "shop_code": shop_code,
      "location_id": location_id,
      "shop_status": shop_status,
      "shop_delete_status": shop_delete_status,
    };
  }
}