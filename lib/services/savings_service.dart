import '../models/savings_contribution.dart';
import '../models/savings_goal.dart';

class SavingsService {
  final List<SavingsGoal> _goals = [];
  final List<SavingsContribution> _contributions = [];
  final Set<int> _usedGoalIds = {};

  void addGoal(SavingsGoal goal) {
    _validateGoal(goal);
    if (_usedGoalIds.contains(goal.id)) {
      throw Exception('Savings goal ID already exists.');
    }
    _goals.add(goal);
    _usedGoalIds.add(goal.id);
  }

  void editGoal(SavingsGoal goal) {
    _validateGoal(goal);
    for (int index = 0; index < _goals.length; index++) {
      if (_goals[index].id == goal.id) {
        _goals[index] = goal;
        return;
      }
    }
    throw Exception('Savings goal not found.');
  }

  void deleteGoal(int id) {
    for (int index = 0; index < _goals.length; index++) {
      if (_goals[index].id == id) {
        _goals.removeAt(index);
        return;
      }
    }
    throw Exception('Savings goal not found.');
  }

  SavingsGoal getGoal(int id) {
    for (final goal in _goals) {
      if (goal.id == id) {
        return goal;
      }
    }
    throw Exception('Savings goal not found.');
  }

  List<SavingsGoal> getGoals() {
    return List<SavingsGoal>.from(_goals);
  }

  void addContribution(SavingsContribution contribution) {
    _validateContribution(contribution);
    getGoal(contribution.goalId);
    for (final item in _contributions) {
      if (item.id == contribution.id) {
        throw Exception('Savings contribution ID already exists.');
      }
    }
    _contributions.add(contribution);
  }

  void editContribution(SavingsContribution contribution) {
    _validateContribution(contribution);
    getGoal(contribution.goalId);
    for (int index = 0; index < _contributions.length; index++) {
      if (_contributions[index].id == contribution.id) {
        _contributions[index] = contribution;
        return;
      }
    }
    throw Exception('Savings contribution not found.');
  }

  void deleteContribution(int id) {
    for (int index = 0; index < _contributions.length; index++) {
      if (_contributions[index].id == id) {
        _contributions.removeAt(index);
        return;
      }
    }
    throw Exception('Savings contribution not found.');
  }

  List<SavingsContribution> getContributions() {
    return List<SavingsContribution>.from(_contributions);
  }

  double getSavedAmount(int goalId) {
    getGoal(goalId);
    double total = 0;
    for (final item in _contributions) {
      if (item.goalId == goalId) {
        total += item.amount;
      }
    }
    return (total * 100).round() / 100;
  }

  double getRemainingTarget(int goalId) {
    final remaining = getGoal(goalId).targetAmount - getSavedAmount(goalId);
    if (remaining < 0) {
      return 0;
    }
    return (remaining * 100).round() / 100;
  }

  double getProgress(int goalId) {
    final goal = getGoal(goalId);
    return getSavedAmount(goalId) / goal.targetAmount;
  }

  double getTotalContributions(int month, int year) {
    if (month < 1 || month > 12 || year < 1) {
      throw Exception('Invalid month or year.');
    }
    double total = 0;
    for (final item in _contributions) {
      if (item.date.month == month && item.date.year == year) {
        total += item.amount;
      }
    }
    return (total * 100).round() / 100;
  }

  void _validateGoal(SavingsGoal goal) {
    if (goal.id <= 0 ||
        goal.name.trim().isEmpty ||
        !goal.targetAmount.isFinite ||
        goal.targetAmount <= 0) {
      throw Exception('Invalid savings goal.');
    }
    _validateCents(goal.targetAmount);
  }

  void _validateContribution(SavingsContribution contribution) {
    if (contribution.id <= 0 ||
        contribution.goalId <= 0 ||
        !contribution.amount.isFinite ||
        contribution.amount <= 0) {
      throw Exception('Invalid savings contribution.');
    }
    _validateCents(contribution.amount);
  }

  void _validateCents(double amount) {
    final cents = amount * 100;
    if (cents > 9007199254740991) {
      throw Exception('Amount is too large.');
    }
    if ((cents - cents.round()).abs() > 0.000001) {
      throw Exception('Amount must have at most two decimal places.');
    }
  }
}
