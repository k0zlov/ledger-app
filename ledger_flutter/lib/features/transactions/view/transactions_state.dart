import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger_client/ledger_client.dart';

enum TransactionListLoad { first, refresh, next, idle }

@immutable
final class TransactionsState extends Equatable {
  const TransactionsState({
    required this.filter,
    this.items = const [],
    this.totalCount = 0,
    this.hasMore = false,
    this.load = TransactionListLoad.first,
    this.failure,
    this.paginationFailure = false,
    this.references,
    this.referencesFailure,
    this.hasLoaded = false,
  });

  final TransactionFilter filter;
  final List<TransactionDetails> items;
  final int totalCount;
  final bool hasMore;
  final TransactionListLoad load;
  final Failure? failure;
  final bool paginationFailure;
  final TransactionReferences? references;
  final Failure? referencesFailure;

  bool get busy => load != TransactionListLoad.idle;

  TransactionsState copyWith({
    TransactionFilter? filter,
    List<TransactionDetails>? items,
    int? totalCount,
    bool? hasMore,
    TransactionListLoad? load,
    Failure? failure,
    bool paginationFailure = false,
    TransactionReferences? references,
    Failure? referencesFailure,
    bool? hasLoaded,
    bool clearReferencesFailure = false,
  }) => TransactionsState(
    filter: filter ?? this.filter,
    items: items ?? this.items,
    totalCount: totalCount ?? this.totalCount,
    hasMore: hasMore ?? this.hasMore,
    load: load ?? this.load,
    failure: failure,
    paginationFailure: paginationFailure,
    hasLoaded: hasLoaded ?? this.hasLoaded,
    references: references ?? this.references,
    referencesFailure: clearReferencesFailure
        ? null
        : referencesFailure ?? this.referencesFailure,
  );

  final bool hasLoaded;

  @override
  List<Object?> get props => [
    hasLoaded,
    filter.toJson(),
    items,
    totalCount,
    hasMore,
    load,
    failure,
    paginationFailure,
    references,
    referencesFailure,
  ];
}
