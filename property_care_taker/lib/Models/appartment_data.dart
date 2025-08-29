class PropertyData {
  final String buildingName;
  final String wing;
  final String type; // Apartment, House, PG
  final String flatNumber;
  final String address1;
  final String address2;
  final String ownerName;
  final String mobile;
  final String alternate;
  final String email;
  final String ownerAddress;

  PropertyData({
    required this.buildingName,
    required this.wing,
    required this.type,
    required this.flatNumber,
    required this.address1,
    required this.address2,
    required this.ownerName,
    required this.mobile,
    required this.alternate,
    required this.email,
    required this.ownerAddress,
  });
}


  List<Map<String, dynamic>> propertyList = [];
