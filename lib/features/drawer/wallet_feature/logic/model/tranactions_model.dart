class TransactionsModel {
  String? id;
  double? amount;
  bool? isAdded;
  String? description;
  String? time;

  TransactionsModel({
    this.id,
    this.amount,
    this.isAdded,
    this.description,
    this.time,
  });

  TransactionsModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    final dynamic amountValue = json['amount'];
    if (amountValue is num) {
      amount = amountValue.toDouble();
    } else if (amountValue is String) {
      amount = double.tryParse(amountValue);
    }
    isAdded = json['isAdded'] as bool?;
    description = json['description']?.toString();
    time = json['time']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['amount'] = amount;
    data['isAdded'] = isAdded;
    data['description'] = description;
    data['time'] = time;
    return data;
  }
}

class PaginateModel {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PaginateModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginateModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return PaginateModel(
      currentPage: parseInt(json['currentPage']),
      lastPage: parseInt(json['lastPage']),
      perPage: parseInt(json['perPage']),
      total: parseInt(json['total']),
    );
  }
}

class TransactionsResponse {
  final List<TransactionsModel> data;
  final PaginateModel? paginate;

  TransactionsResponse({
    required this.data,
    this.paginate,
  });

  factory TransactionsResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = (json['data'] as List<dynamic>? ) ?? <dynamic>[];
    final List<TransactionsModel> items = list
        .map((e) => TransactionsModel.fromJson(e as Map<String, dynamic>))
        .toList();

    PaginateModel? paginate;
    if (json['paginate'] is Map<String, dynamic>) {
      paginate = PaginateModel.fromJson(json['paginate'] as Map<String, dynamic>);
    }

    return TransactionsResponse(data: items, paginate: paginate);
  }
}