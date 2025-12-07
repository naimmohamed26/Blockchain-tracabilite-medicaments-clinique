class AuditResultDto {
  final String identifiantColis;
  final bool isValid;
  final int nombreEvenements;
  final String message;
  final String? details;

  AuditResultDto({
    required this.identifiantColis,
    required this.isValid,
    required this.nombreEvenements,
    required this.message,
    this.details,
  });

  factory AuditResultDto.fromJson(Map<String, dynamic> json) {
    return AuditResultDto(
      identifiantColis: json['identifiantColis'] as String,
      isValid: json['isValid'] as bool,
      nombreEvenements: json['nombreEvenements'] as int,
      message: json['message'] as String,
      details: json['details'] as String?,
    );
  }
}
