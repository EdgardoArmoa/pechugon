// Crear el Modelo de Datos
class Order {
  final int id;
  final String status;
  final String dateCreated;
  final String total;
  final Billing billing;

  Order({
    required this.id,
    required this.status,
    required this.dateCreated,
    required this.total,
    required this.billing,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      status: json['status'],
      dateCreated: json['date_created'],
      total: json['total'],
      billing: Billing.fromJson(json['billing']),
    );
  }
}

class Billing {
  final String firstName;
  final String lastName;
  final String address1;

  Billing({
    required this.firstName,
    required this.lastName,
    required this.address1,
  });

  factory Billing.fromJson(Map<String, dynamic> json) {
    return Billing(
      firstName: json['first_name'],
      lastName: json['last_name'],
      address1: json['address_1'],
    );
  }
}
