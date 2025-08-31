class WalkinCustomers {
    WalkinCustomers({
        required this.data,
    });

    final List<Datum> data;

    factory WalkinCustomers.fromJson(Map<String, dynamic> json){ 
        return WalkinCustomers(
            data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        );
    }

    Map<String, dynamic> toJson() => {
        "data": data.map((x) => x?.toJson()).toList(),
    };

}

class Datum {
    Datum({
        required this.id,
        required this.saloonId,
        required this.code,
        required this.name,
        required this.icon,
        required this.description,
        required this.price,
        required this.duration,
        required this.status,
        required this.deleteStatus,
        required this.createdAt,
        required this.updatedAt,
    });

    final int? id;
    final int? saloonId;
    final String? code;
    final String? name;
    final String? icon;
    final String? description;
    final String? price;
    final int? duration;
    final int? status;
    final int? deleteStatus;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory Datum.fromJson(Map<String, dynamic> json){ 
        return Datum(
            id: json["id"],
            saloonId: json["saloon_id"],
            code: json["code"],
            name: json["name"],
            icon: json["icon"],
            description: json["description"],
            price: json["price"],
            duration: json["duration"],
            status: json["status"],
            deleteStatus: json["delete_status"],
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "saloon_id": saloonId,
        "code": code,
        "name": name,
        "icon": icon,
        "description": description,
        "price": price,
        "duration": duration,
        "status": status,
        "delete_status": deleteStatus,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

}
