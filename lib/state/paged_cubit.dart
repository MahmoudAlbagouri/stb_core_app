import 'package:equatable/equatable.dart';

import '../utils/json.dart';
import 'resource_cubit.dart';

/// صفحات قائمة كما يعيدها السيرفر (`{ data, total, page, totalPages }`)، تتراكم
/// مع التمرير.
class Paged<T> extends Equatable {
  const Paged({
    required this.items,
    this.total = 0,
    this.page = 1,
    this.totalPages = 1,
  });

  factory Paged.fromJson(JsonMap json, T Function(JsonMap) map) => Paged(
    items: json.mapList('data').map(map).toList(),
    total: json.integer('total'),
    page: json.integer('page', 1),
    totalPages: json.integer('totalPages', 1),
  );

  final List<T> items;
  final int total;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  Paged<T> append(Paged<T> next) => Paged(
    items: [...items, ...next.items],
    total: next.total,
    page: next.page,
    totalPages: next.totalPages,
  );

  @override
  List<Object?> get props => [items, total, page, totalPages];
}

/// قائمة بصفحات: كل ما في [ResourceCubit]، و[loadMore] عند نهاية التمرير.
class PagedCubit<T> extends ResourceCubit<Paged<T>> {
  PagedCubit(Future<Paged<T>> Function(int page) fetch)
    : _fetchPage = fetch,
      super(() => fetch(1));

  final Future<Paged<T>> Function(int page) _fetchPage;
  bool _loadingMore = false;

  /// الصفحة التالية. فشلها يُترك لتمرير قادم: ما هو معروض لا يتأثر.
  Future<void> loadMore() async {
    final current = state.dataOrNull;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _fetchPage(current.page + 1);
      // تحديث أو فلتر جديد وصل أثناء الجلب: صفحته لم تعد تتمة لما هو معروض
      if (identical(state.dataOrNull, current)) replace(current.append(next));
    } on Object {
      // يُعاد مع التمرير التالي
    } finally {
      _loadingMore = false;
    }
  }
}
