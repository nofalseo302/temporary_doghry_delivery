class AboutSedaModel {
  final String id;
  final String type;
  final List<AboutItem> items;
  final ContactInfo contactInfo;
  final SocialMedia socialMedia;

  AboutSedaModel({
    required this.id,
    required this.type,
    required this.items,
    required this.contactInfo,
    required this.socialMedia,
  });

  factory AboutSedaModel.fromJson(Map<String, dynamic> json) {
    return AboutSedaModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => AboutItem.fromJson(e))
          .toList() ??
          [],
      contactInfo:
      ContactInfo.fromJson(json['contactInfo'] ?? <String, dynamic>{}),
      socialMedia:
      SocialMedia.fromJson(json['socialMedia'] ?? <String, dynamic>{}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'items': items.map((e) => e.toJson()).toList(),
      'contactInfo': contactInfo.toJson(),
      'socialMedia': socialMedia.toJson(),
    };
  }
}

class AboutItem {
  final String title;
  final String description;

  AboutItem({
    required this.title,
    required this.description,
  });

  factory AboutItem.fromJson(Map<String, dynamic> json) {
    return AboutItem(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
    };
  }
}

class ContactInfo {
  final String phone;
  final String email;
  final String supportEmail;

  ContactInfo({
    required this.phone,
    required this.email,
    required this.supportEmail,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      supportEmail: json['supportEmail'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'email': email,
      'supportEmail': supportEmail,
    };
  }
}

class SocialMedia {
  final String instagram;
  final String facebook;
  final String telegram;
  final String twitter;

  SocialMedia({
    required this.instagram,
    required this.facebook,
    required this.telegram,
    required this.twitter,
  });

  factory SocialMedia.fromJson(Map<String, dynamic> json) {
    return SocialMedia(
      instagram: json['instagram'] ?? '',
      facebook: json['facebook'] ?? '',
      telegram: json['telegram'] ?? '',
      twitter: json['twitter'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'instagram': instagram,
      'facebook': facebook,
      'telegram': telegram,
      'twitter': twitter,
    };
  }
}
