class PaginationMetadata {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PaginationMetadata({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginationMetadata.fromJson(Map<String, dynamic> json) {
    return PaginationMetadata(
      currentPage: json['currentPage'] ?? 1,
      lastPage: json['lastPage'] ?? 1,
      perPage: json['perPage'] ?? 10,
      total: json['total'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPage': currentPage,
      'lastPage': lastPage,
      'perPage': perPage,
      'total': total,
    };
  }

  bool get hasMorePages => currentPage < lastPage;
  bool get isFirstPage => currentPage == 1;
  bool get isLastPage => currentPage >= lastPage;

  @override
  String toString() {
    return 'PaginationMetadata(page: $currentPage/$lastPage, perPage: $perPage, total: $total, hasMore: $hasMorePages)';
  }
}






