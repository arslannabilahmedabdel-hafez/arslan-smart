class AppSettingsModel {
  final String appName;
  final String? logoUrl;
  final String? phone;
  final String? email;
  final String? address;
  final String? whatsapp;
  final String? about;
  final String currency;
  final String primaryColor;

  const AppSettingsModel({
    this.appName = 'ARSLAN SMART',
    this.logoUrl,
    this.phone,
    this.email,
    this.address,
    this.whatsapp,
    this.about,
    this.currency = 'ر.س',
    this.primaryColor = '#2E7BFF',
  });

  factory AppSettingsModel.fromMap(Map<String, dynamic> map) {
    return AppSettingsModel(
      appName: (map['app_name'] as String?)?.trim().isNotEmpty == true
          ? map['app_name'] as String
          : 'ARSLAN SMART',
      logoUrl: map['logo_url'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      whatsapp: map['whatsapp'] as String?,
      about: map['about'] as String?,
      currency: (map['currency'] as String?)?.isNotEmpty == true
          ? map['currency'] as String
          : 'ر.س',
      primaryColor: (map['primary_color'] as String?)?.isNotEmpty == true
          ? map['primary_color'] as String
          : '#2E7BFF',
    );
  }

  Map<String, dynamic> toUpdateMap() => <String, dynamic>{
        'app_name': appName,
        'logo_url': logoUrl,
        'phone': phone,
        'email': email,
        'address': address,
        'whatsapp': whatsapp,
        'about': about,
        'currency': currency,
        'primary_color': primaryColor,
      };

  AppSettingsModel copyWith({
    String? appName,
    String? logoUrl,
    String? phone,
    String? email,
    String? address,
    String? whatsapp,
    String? about,
    String? currency,
    String? primaryColor,
  }) {
    return AppSettingsModel(
      appName: appName ?? this.appName,
      logoUrl: logoUrl ?? this.logoUrl,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      whatsapp: whatsapp ?? this.whatsapp,
      about: about ?? this.about,
      currency: currency ?? this.currency,
      primaryColor: primaryColor ?? this.primaryColor,
    );
  }
}
