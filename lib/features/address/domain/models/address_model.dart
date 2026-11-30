class AddressModel {
  int? id;
  String? contactPersonName;
  String? addressType;
  String? address;
  String? city;
  String? zip;
  String? phone;
  String? createdAt;
  String? updatedAt;
  String? state;
  String? country;
  String? latitude;
  String? longitude;
  bool? isBilling;
  String? guestId;
  String? email;
  String? district;
  String? area;
  String? street;
  String? landmark;
  String? buildingNumber;
  String? floor;
  String? unitNumber;
  String? companyDetails;
  AddressModel({
    this.id,
    this.contactPersonName,
    this.addressType,
    this.address,
    this.city,
    this.zip,
    this.phone,
    this.createdAt,
    this.updatedAt,
    this.state,
    this.country,
    this.latitude,
    this.longitude,
    this.isBilling,
    this.guestId,
    this.email,
    this.district,
    this.area,
    this.street,
    this.landmark,
    this.buildingNumber,
    this.floor,
    this.unitNumber,
    this.companyDetails,
  });

  AddressModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    contactPersonName = json['contact_person_name'];
    addressType = json['address_type'];
    address = json['address'];
    city = json['city'];
    zip = json['zip'];
    phone = json['phone'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    state = json['state'];
    country = json['country'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    isBilling = [true, 1, '1'].contains(json['is_billing']);
    email = json['email'];
    district = json['district'];
    area = json['area'];
    street = json['street'];
    landmark = json['landmark'];
    buildingNumber = json['building_number'];
    floor = json['floor'];
    unitNumber = json['unit_number'];
    companyDetails = json['company_details'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['contact_person_name'] = contactPersonName;
    data['address_type'] = addressType;
    data['address'] = address;
    data['city'] = city;
    data['zip'] = zip;
    data['phone'] = phone;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['state'] = state;
    data['country'] = country;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['is_billing'] = isBilling;
    data['guest_id'] = guestId;
    data['email'] = email;
    data['district'] = district;
    data['area'] = area;
    data['street'] = street;
    data['landmark'] = landmark;
    data['building_number'] = buildingNumber;
    data['floor'] = floor;
    data['unit_number'] = unitNumber;
    data['company_details'] = companyDetails;
    return data;
  }
}
