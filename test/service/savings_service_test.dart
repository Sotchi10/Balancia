import 'package:balancia/models/savings_contribution.dart';
import 'package:balancia/models/savings_goal.dart';
import 'package:balancia/services/savings_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SavingsService', () {
    test('creates, edits and deletes goals', () {
      final savings = SavingsService();
      savings.addGoal(SavingsGoal(id: 1, name: 'Laptop', targetAmount: 500));
      savings.editGoal(
        SavingsGoal(id: 1, name: 'New laptop', targetAmount: 600),
      );
      expect(savings.getGoal(1).name, 'New laptop');
      expect(savings.getGoals(), hasLength(1));
      savings.deleteGoal(1);
      expect(savings.getGoals(), isEmpty);
    });

    test('tracks contributions, progress and remaining target', () {
      final savings = SavingsService();
      savings.addGoal(SavingsGoal(id: 1, name: 'Laptop', targetAmount: 500));
      savings.addContribution(
        SavingsContribution(
          id: 1,
          goalId: 1,
          amount: 100,
          date: DateTime(2026, 1, 2),
        ),
      );
      expect(savings.getSavedAmount(1), 100);
      expect(savings.getProgress(1), 0.2);
      expect(savings.getRemainingTarget(1), 400);
      expect(savings.getTotalContributions(1, 2026), 100);
      expect(savings.getTotalContributions(2, 2026), 0);
      savings.editContribution(
        SavingsContribution(
          id: 1,
          goalId: 1,
          amount: 150,
          date: DateTime(2026, 2, 2),
        ),
      );
      expect(savings.getTotalContributions(1, 2026), 0);
      expect(savings.getSavedAmount(1), 150);
      savings.deleteContribution(1);
      expect(savings.getSavedAmount(1), 0);
    });

    test('rejects invalid goals and contributions', () {
      final savings = SavingsService();
      expect(() {
        savings.addGoal(SavingsGoal(id: 1, name: ' ', targetAmount: 100));
      }, throwsException);
      expect(() {
        savings.addGoal(SavingsGoal(id: 1, name: 'Goal', targetAmount: 0));
      }, throwsException);
      savings.addGoal(SavingsGoal(id: 1, name: 'Goal', targetAmount: 100));
      expect(() {
        savings.addContribution(
          SavingsContribution(
            id: 1,
            goalId: 1,
            amount: -1,
            date: DateTime(2026, 1, 1),
          ),
        );
      }, throwsException);
      expect(() {
        savings.addContribution(
          SavingsContribution(
            id: 1,
            goalId: 99,
            amount: 10,
            date: DateTime(2026, 1, 1),
          ),
        );
      }, throwsException);
    });

    test(
      'keeps monthly savings after goal deletion without reusing its ID',
      () {
        final savings = SavingsService();
        savings.addGoal(SavingsGoal(id: 1, name: 'Goal', targetAmount: 200));
        savings.addContribution(
          SavingsContribution(
            id: 1,
            goalId: 1,
            amount: 50,
            date: DateTime(2026, 1, 1),
          ),
        );
        savings.deleteGoal(1);
        expect(savings.getTotalContributions(1, 2026), 50);
        expect(() {
          savings.addGoal(
            SavingsGoal(id: 1, name: 'Different goal', targetAmount: 100),
          );
        }, throwsException);
      },
    );
  });
}
