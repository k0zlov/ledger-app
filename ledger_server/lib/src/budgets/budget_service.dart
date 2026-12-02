import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/budgets/budget_calculations.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/shared/month_bounds.dart';
import 'package:ledger_server/src/transactions/expense_aggregation.dart';
import 'package:serverpod/serverpod.dart';

class BudgetService {
  static const _snapshot = TransactionSettings(
    isolationLevel: IsolationLevel.repeatableRead,
  );
  static const _write = TransactionSettings(
    isolationLevel: IsolationLevel.readCommitted,
  );
  static const _uniqueBudgetIndex = 'budgets_user_category_year_month_uidx';

  static Future<BudgetOverview> getOverview(
    Session session,
    MonthPeriod period,
  ) {
    requireAuthUserId(session);
    final (start, end) = _monthRange(period.month, period.year);
    return session.db.transaction((transaction) async {
      final budgets = await findPeriod(session, period, transaction);
      final expenses = await ExpenseAggregation.byCategory(
        session,
        start: start,
        end: end,
        transaction: transaction,
      );
      final categories = await ExpenseAggregation.loadCategories(session, {
        for (final budget in budgets) budget.categoryId,
        for (final id in expenses.keys) ?id,
      }, transaction);
      return BudgetCalculations.overview(
        period: period,
        budgets: summarizePeriod(budgets, categories, expenses),
        categories: categories,
        expenses: expenses,
      );
    }, settings: _snapshot);
  }

  static Future<List<BudgetSummary>> getAll(
    Session session,
    MonthPeriod period,
  ) {
    requireAuthUserId(session);
    final (start, end) = _monthRange(period.month, period.year);
    return session.db.transaction((transaction) async {
      final budgets = await findPeriod(session, period, transaction);
      if (budgets.isEmpty) return <BudgetSummary>[];
      final ids = {for (final budget in budgets) budget.categoryId};
      final expenses = await ExpenseAggregation.byCategory(
        session,
        start: start,
        end: end,
        categoryIds: ids,
        transaction: transaction,
      );
      final categories = await ExpenseAggregation.loadCategories(
        session,
        ids,
        transaction,
      );
      return summarizePeriod(budgets, categories, expenses);
    }, settings: _snapshot);
  }

  static Future<BudgetSummary> get(Session session, int id) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final budget = await _find(session, owner, id, transaction);
      final category = await _category(
        session,
        owner,
        budget.categoryId,
        transaction,
      );
      return _summary(session, budget, category, transaction);
    }, settings: _snapshot);
  }

  static Future<BudgetSummary> create(
    Session session,
    CreateBudgetRequest request,
  ) async {
    final owner = requireAuthUserId(session);
    final range = _monthRange(request.month, request.year);
    _validateAmount(request.amount);
    try {
      return await session.db.transaction((transaction) async {
        final category = await _category(
          session,
          owner,
          request.categoryId,
          transaction,
          forShare: true,
        );
        if (category.isArchived) {
          throw BudgetException(
            reason: BudgetErrorReason.archivedCategory,
            message: 'Restore the category before creating a budget for it.',
            field: 'categoryId',
          );
        }
        final now = DateTime.now().toUtc();
        final budget = await Budget.db.insertRow(
          session,
          Budget(
            authUserId: owner,
            categoryId: request.categoryId,
            amount: request.amount,
            month: request.month,
            year: request.year,
            createdAt: now,
            updatedAt: now,
          ),
          transaction: transaction,
        );
        return _summary(session, budget, category, transaction, range: range);
      }, settings: _write);
    } on DatabaseUniqueViolationException catch (error) {
      if (error.constraintName != _uniqueBudgetIndex) rethrow;
      throw BudgetException(
        reason: BudgetErrorReason.duplicateBudget,
        message: 'A budget already exists for this category and month.',
        field: 'categoryId',
      );
    }
  }

  static Future<BudgetSummary> update(
    Session session,
    int id,
    UpdateBudgetRequest request,
  ) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final budget = await _find(
        session,
        owner,
        id,
        transaction,
        forUpdate: true,
      );
      _validateAmount(request.amount);
      final category = await _category(
        session,
        owner,
        budget.categoryId,
        transaction,
      );

      if (budget.amount == request.amount) {
        return _summary(session, budget, category, transaction);
      }

      final rows = await Budget.db.updateWhere(
        session,
        where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
        columnValues: (t) => [
          t.amount(request.amount),
          t.updatedAt(DateTime.now().toUtc()),
        ],
        transaction: transaction,
      );
      return _summary(session, rows.single, category, transaction);
    }, settings: _write);
  }

  static Future<void> delete(Session session, int id) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      await _find(session, owner, id, transaction, forUpdate: true);
      await Budget.db.deleteWhere(
        session,
        where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
        transaction: transaction,
        noReturn: true,
      );
    }, settings: _write);
  }

  /// Reads the validated period in the caller's reporting snapshot.
  static Future<List<Budget>> findPeriod(
    Session session,
    MonthPeriod period,
    Transaction transaction,
  ) {
    final owner = requireAuthUserId(session);
    return Budget.db.find(
      session,
      where: (t) =>
          t.authUserId.equals(owner) &
          t.year.equals(period.year) &
          t.month.equals(period.month),
      orderBy: (t) => t.categoryId,
      transaction: transaction,
    );
  }

  static Future<Budget> _find(
    Session session,
    UuidValue owner,
    int id,
    Transaction transaction, {
    bool forUpdate = false,
  }) async {
    final budget = await Budget.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      lockMode: forUpdate ? LockMode.forUpdate : null,
      transaction: transaction,
    );
    if (budget == null) {
      throw BudgetException(
        reason: BudgetErrorReason.notFound,
        message: 'Budget not found.',
      );
    }
    return budget;
  }

  static Future<Category> _category(
    Session session,
    UuidValue owner,
    int id,
    Transaction transaction, {
    bool forShare = false,
  }) async => _requireExpenseCategory(
    await Category.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      lockMode: forShare ? LockMode.forShare : null,
      transaction: transaction,
    ),
  );

  static Category _requireExpenseCategory(Category? category) {
    if (category == null || category.type != CategoryType.expense) {
      throw BudgetException(
        reason: BudgetErrorReason.invalidCategory,
        message: 'Select an owned expense category.',
        field: 'categoryId',
      );
    }
    return category;
  }

  static List<BudgetSummary> summarizePeriod(
    List<Budget> budgets,
    Map<int, Category> categories,
    Map<int?, BigInt> expenses,
  ) => [
    for (final budget in budgets)
      BudgetCalculations.summarize(
        budget,
        _requireExpenseCategory(categories[budget.categoryId]),
        expenses[budget.categoryId] ?? BigInt.zero,
      ),
  ];

  static Future<BudgetSummary> _summary(
    Session session,
    Budget budget,
    Category category,
    Transaction transaction, {
    (DateTime, DateTime)? range,
  }) async {
    final (start, end) = range ?? _monthRange(budget.month, budget.year);
    final expenses = await ExpenseAggregation.byCategory(
      session,
      start: start,
      end: end,
      categoryIds: {budget.categoryId},
      transaction: transaction,
    );
    return BudgetCalculations.summarize(
      budget,
      category,
      expenses[budget.categoryId] ?? BigInt.zero,
    );
  }

  static (DateTime, DateTime) _monthRange(int month, int year) =>
      monthBounds(month, year, invalid: _invalid);

  static void _validateAmount(int amount) {
    // Dart VM ints and PostgreSQL BIGINT have the same signed range.
    if (amount <= 0) _invalid('amount', 'Amount must be a positive integer.');
  }

  static Never _invalid(String field, String message) => throw BudgetException(
    reason: BudgetErrorReason.invalidInput,
    message: message,
    field: field,
  );
}
