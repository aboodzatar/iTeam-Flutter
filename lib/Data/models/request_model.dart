class ITFactoryRequestDto {
  final int? id;
  final String? userId;
  final String? requestType;
  final String? title;
  final String? details;
  final String? whatsAppLink;
  final String? status;
  final DateTime? createdAt;
  final String? adminNotes;
  final bool? isLost;
  final String? materialLink;

  ITFactoryRequestDto({
    this.id,
    this.userId,
    this.requestType,
    this.title,
    this.details,
    this.whatsAppLink,
    this.status,
    this.createdAt,
    this.adminNotes,
    this.isLost,
    this.materialLink,
  });

  factory ITFactoryRequestDto.fromJson(Map<String, dynamic> json) {
    return ITFactoryRequestDto(
      id: json['id'] as int?,
      userId: json['userId'] as String?,
      requestType: json['requestType'] as String?,
      title: json['title'] as String?,
      details: json['details'] as String?,
      whatsAppLink: json['whatsAppLink'] as String?,
      status: json['status'] as String?,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      adminNotes: json['adminNotes'] as String?,
      isLost: json['isLost'] as bool?,
      materialLink: json['materialLink'] as String?,
    );
  }
}
