import 'dart:async';

import 'package:aprop/features/profile/models/xp_history.dart';
import 'package:aprop/features/profile/presentation/view_models/xp_history_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_xp_history_repository.dart';

void main() {
  late FakeXpHistoryRepository repository;
  late XpHistoryViewModel model;
  setUp(() {
    repository = FakeXpHistoryRepository();
    model = XpHistoryViewModel(userId: 'a', repository: repository);
  });
  tearDown(() => model.dispose());

  test('Loads once while pending, exposes loading and retains a successful empty state', () async {
    final pending = Completer<XpHistoryPage>();
    repository.onGet = (_) => pending.future;
    expect(model.entries, isNull);
    final first = model.load();
    expect(model.isLoading, isTrue);
    await model.load();
    expect(repository.requests, hasLength(1));
    pending.complete(historyPage());
    await first;
    expect(model.entries, isEmpty);
    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
    expect(model.hasMore, isFalse);
  });

  test(
    'An initial failure remains an error and retry loads the confirmed history',
    () async {
      repository.onGet = (_) async => throw StateError('offline');
      await model.load();
      expect(model.entries, isNull);
      expect(model.errorMessage, isNotNull);
      expect(model.isLoading, isFalse);
      final entry = historyEntry();
      repository.onGet = (_) async => historyPage(items: [entry]);
      await model.load();
      expect(model.entries, [entry]);
      expect(model.errorMessage, isNull);
    },
  );

  test('Failed refresh keeps the confirmed records and their total', () async {
    repository.result = historyPage(items: [historyEntry()]);
    await model.load();
    final confirmed = model.entries;
    repository.onGet = (_) async => throw StateError('offline');
    await model.load();
    expect(model.entries, same(confirmed));
    expect(model.total, 1);
    expect(model.errorMessage, isNotNull);
  });

  test(
    'Appends pages without discarding distinct identical gains, then stops',
    () async {
      final entry = historyEntry();
      repository.result = historyPage(items: List.filled(20, entry), total: 21);
      await model.load();
      final pending = Completer<XpHistoryPage>();
      repository.onGet = (_) => pending.future;
      final more = model.loadMore();
      expect(model.isLoadingMore, isTrue);
      await model.loadMore();
      expect(repository.requests.map((r) => r.pageNum), [0, 1]);
      pending.complete(historyPage(items: [entry], pageNum: 1, total: 21));
      await more;
      expect(model.entries, hasLength(21));
      expect(model.hasMore, isFalse);
      expect(model.isLoadingMore, isFalse);
      expect(() => model.entries!.clear(), throwsUnsupportedError);
      await model.loadMore();
      expect(repository.requests, hasLength(2));
    },
  );

  test('A continuation failure keeps data and retries the same page', () async {
    repository.result = historyPage(
      items: List.generate(20, (_) => historyEntry()),
      total: 21,
    );
    await model.load();
    repository.onGet = (_) async => throw StateError('offline');
    await model.loadMore();
    expect(model.entries, hasLength(20));
    expect(model.errorMessage, isNull);
    expect(model.loadMoreError, isNotNull);
    repository.onGet = (_) async =>
        historyPage(items: [historyEntry()], total: 21, pageNum: 1);
    await model.loadMore();
    expect(repository.requests.map((r) => r.pageNum), [0, 1, 1]);
    expect(model.entries, hasLength(21));
    expect(model.loadMoreError, isNull);
  });

  test('A refresh wins over an older pending continuation', () async {
    repository.result = historyPage(
      items: List.generate(20, (_) => historyEntry()),
      total: 21,
    );
    await model.load();
    final pending = Completer<XpHistoryPage>();
    repository.onGet = (r) => r.pageNum == 1
        ? pending.future
        : Future.value(historyPage(items: [historyEntry(points: 30)]));
    final old = model.loadMore();
    await model.load();
    pending.complete(
      historyPage(items: [historyEntry(points: 10)], pageNum: 1, total: 21),
    );
    await old;
    expect(model.entries!.map((e) => e.points), [30]);
    expect(model.total, 1);
    expect(model.isLoadingMore, isFalse);
  });

  test('Awards arriving between pages cause a fresh snapshot, not duplicate offsets', () async {
    repository.result = historyPage(
      items: List.generate(20, (_) => historyEntry()),
      total: 21,
    );
    await model.load();
    repository.onGet = (r) async => r.pageNum == 1
        ? historyPage(items: [historyEntry()], pageNum: 1, total: 22)
        : historyPage(
            items: List.generate(20, (_) => historyEntry(points: 30)),
            total: 22,
          );
    await model.loadMore();
    expect(repository.requests.map((r) => r.pageNum), [0, 1, 0]);
    expect(model.entries, hasLength(20));
    expect(model.entries!.first.points, 30);
    expect(model.total, 22);
    expect(model.hasMore, isTrue);
    expect(model.isLoading, isFalse);
    expect(model.isLoadingMore, isFalse);
  });

  test(
    'An unexpectedly empty continuation is retryable, not an endless load loop',
    () async {
      repository.result = historyPage(
        items: List.generate(20, (_) => historyEntry()),
        total: 21,
      );
      await model.load();
      repository.onGet = (_) async => historyPage(pageNum: 1, total: 21);
      await model.loadMore();
      expect(model.loadMoreError, isNotNull);
      expect(model.isLoadingMore, isFalse);
      expect(model.entries, hasLength(20));
    },
  );

  test('Cannot request a continuation before loading the account', () async {
    await model.loadMore();
    expect(repository.requests, isEmpty);
  });

  for (final continuation in [false, true]) {
    test(
      'Disposed model ignores late ${continuation ? 'continuation' : 'initial'} responses',
      () async {
        final disposable = XpHistoryViewModel(
          userId: 'old-account',
          repository: repository,
        );
        if (continuation) {
          repository.result = historyPage(
            items: List.generate(20, (_) => historyEntry()),
            total: 21,
          );
          await disposable.load();
        }
        final pending = Completer<XpHistoryPage>();
        repository.onGet = (_) => pending.future;
        final request = continuation
            ? disposable.loadMore()
            : disposable.load();
        disposable.dispose();
        pending.completeError(StateError('late failure'));
        await request;
        await disposable.load();
        await disposable.loadMore();
        expect(
          repository.requests.every((r) => r.userId == 'old-account'),
          isTrue,
        );
        expect(repository.requests, hasLength(continuation ? 2 : 1));
      },
    );
  }
}
