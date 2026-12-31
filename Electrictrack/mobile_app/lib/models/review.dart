class StationReview {
  final String id;
  final String stationId;
  final String userName;
  final int rating;
  final String comment;
  final String note;
  final DateTime? createdAt;

  const StationReview({
    required this.id,
    required this.stationId,
    required this.userName,
    required this.rating,
    required this.comment,
    this.note = '',
    this.createdAt,
  });

  factory StationReview.fromJson(Map<String, dynamic> json) {
    return StationReview(
      id: (json['_id'] ?? '').toString(),
      stationId: (json['stationId'] ?? '').toString(),
      userName: (json['userName'] ?? 'EV Driver').toString(),
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: (json['comment'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
