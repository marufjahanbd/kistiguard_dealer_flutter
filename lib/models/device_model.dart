class DeviceModel {
  final int id;
  final String imei1;
  final String? imei2;
  final String? brand;
  final String model;
  final String lockStatus; // 'unlocked', 'locked'
  final String? lockMessage;
  final double totalPrice;
  final double downPayment;
  final double totalInstallments;
  final String? customerName;
  final String? customerPhone;

  DeviceModel({
    required this.id,
    required this.imei1,
    this.imei2,
    this.brand,
    required this.model,
    required this.lockStatus,
    this.lockMessage,
    required this.totalPrice,
    required this.downPayment,
    required this.totalInstallments,
    this.customerName,
    this.customerPhone,
  });

  bool get isLocked => lockStatus.toLowerCase() == 'locked';

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    String? cName;
    String? cPhone;
    if (json['customer'] != null && json['customer'] is Map) {
      cName = json['customer']['name'];
      cPhone = json['customer']['phone'];
    }

    return DeviceModel(
      id: json['id'] ?? 0,
      imei1: json['imei_1'] ?? '',
      imei2: json['imei_2'],
      brand: json['brand'],
      model: json['model'] ?? '',
      lockStatus: json['lock_status'] ?? 'unlocked',
      lockMessage: json['lock_message'],
      totalPrice: (json['total_price'] != null) ? double.tryParse(json['total_price'].toString()) ?? 0.0 : 0.0,
      downPayment: (json['down_payment'] != null) ? double.tryParse(json['down_payment'].toString()) ?? 0.0 : 0.0,
      totalInstallments: (json['total_installments'] != null) ? double.tryParse(json['total_installments'].toString()) ?? 0.0 : 0.0,
      customerName: cName,
      customerPhone: cPhone,
    );
  }
}
