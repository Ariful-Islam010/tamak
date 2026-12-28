import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quit_mate/models/money_saving_model.dart';
import 'package:quit_mate/providers/money_saver_provider.dart';
import 'package:quit_mate/utils/number_utils.dart';

/// MoneySaverProvider-এর pure logic টেস্ট করার জন্য
/// একটি টেস্টযোগ্য সাবক্লাস তৈরি করা হয়েছে
/// যেটি HiveHelper বা HTTP ছাড়াই কাজ করে
class TestableMoneySaverProvider extends MoneySaverProvider {
  TestableMoneySaverProvider() : super.testable();
}

void main() {
  group('MoneySaverProvider - getAllocatedSavings() Unit Tests', () {
    late MoneySaverProvider provider;

    setUp(() {
      provider = MoneySaverProvider.testable();
    });

    test('কোনো Dream না থাকলে খালি লিস্ট রিটার্ন করে', () {
      provider.setTestData(totalSavings: 500, dreams: []);
      expect(provider.getAllocatedSavings(), isEmpty);
    });

    test('১টি Dream থাকলে পুরো সেভিংস সেটিতেই বরাদ্দ হয়', () {
      provider.setTestData(
        totalSavings: 500,
        dreams: [
          {'title': 'বই', 'target': 1000},
        ],
      );
      final allocations = provider.getAllocatedSavings();
      expect(allocations[0], equals(500));
    });

    test('Dream পূরণ হলে বাকি টাকা পরেরটিতে যায়', () {
      provider.setTestData(
        totalSavings: 1500,
        dreams: [
          {'title': 'বই', 'target': 1000},  // index 0 = নতুন
          {'title': 'কলম', 'target': 500},  // index 1 = পুরনো
        ],
      );
      final allocations = provider.getAllocatedSavings();
      // পুরনো dream (index 1) আগে পূরণ হয়: ৫০০
      expect(allocations[1], equals(500));
      // নতুন dream (index 0): ১৫০০ - ৫০০ = ১০০০
      expect(allocations[0], equals(1000));
    });

    test('টাকা কম থাকলে আংশিক বরাদ্দ হয়', () {
      provider.setTestData(
        totalSavings: 200,
        dreams: [
          {'title': 'বই', 'target': 1000},
        ],
      );
      expect(provider.getAllocatedSavings()[0], equals(200));
    });

    test('hasUnachievedDream — Dream না থাকলে false দেখায়', () {
      provider.setTestData(totalSavings: 0, dreams: []);
      expect(provider.hasUnachievedDream, isFalse);
    });

    test('hasUnachievedDream — টাকা কম থাকলে true দেখায়', () {
      provider.setTestData(
        totalSavings: 100,
        dreams: [
          {'title': 'বই', 'target': 1000},
        ],
      );
      expect(provider.hasUnachievedDream, isTrue);
    });

    test('hasUnachievedDream — সব Dream পূরণ হলে false দেখায়', () {
      provider.setTestData(
        totalSavings: 1000,
        dreams: [
          {'title': 'বই', 'target': 1000},
        ],
      );
      expect(provider.hasUnachievedDream, isFalse);
    });
  });

  group('MoneySaverProvider - 3x Money Addition Lifecycle Tests', () {
    late MoneySaverProvider provider;

    setUp(() {
      provider = MoneySaverProvider.testable();
    });

    test('৩ বার টাকা যোগ করার সম্পূর্ণ ফ্লো (Dream 1 -> পূরণ -> Dream 2)', () async {
      // শুরুতে Dream 1 যোগ (লক্ষ্য: ৳৩০০)
      final addedDream1 = await provider.addDream('সাইকেল লাইট', 300, Colors.blue);
      expect(addedDream1, isTrue);
      expect(provider.hasUnachievedDream, isTrue);
      expect(provider.dreams.length, equals(1));

      // Add #1: ৳১০০ যোগ
      final add1 = await provider.addMoney(100);
      expect(add1, isTrue);
      expect(provider.totalSavings, equals(100));
      expect(provider.hasAddedMoneyToday, isTrue);
      expect(provider.getAllocatedSavings()[0], equals(100));
      expect(provider.hasUnachievedDream, isTrue);

      // একই দিনে ২য় বার যোগ করলে false রিটার্ন করবে (daily guard)
      final duplicateAdd = await provider.addMoney(50);
      expect(duplicateAdd, isFalse);
      expect(provider.totalSavings, equals(100));

      // অপূর্ণ স্বপ্ন থাকায় নতুন স্বপ্ন যোগ করা যাবে না
      final blockedDream = await provider.addDream('ঘড়ি', 500, Colors.green);
      expect(blockedDream, isFalse);

      // Add #2: পরের দিন ৳২০০ যোগ
      provider.resetDailyFlagForTest();
      final add2 = await provider.addMoney(200);
      expect(add2, isTrue);
      expect(provider.totalSavings, equals(300));
      expect(provider.getAllocatedSavings()[0], equals(300));
      expect(provider.hasUnachievedDream, isFalse);

      // Dream 1 পূরণ হওয়ায় এখন Dream 2 যোগ করা যাবে (লক্ষ্য: ৳৫০০)
      final addedDream2 = await provider.addDream('হাতঘড়ি', 500, Colors.green);
      expect(addedDream2, isTrue);
      expect(provider.dreams.length, equals(2));
      expect(provider.hasUnachievedDream, isTrue);

      // Add #3: পরের দিন ৳২৫০ যোগ
      provider.resetDailyFlagForTest();
      final add3 = await provider.addMoney(250);
      expect(add3, isTrue);
      expect(provider.totalSavings, equals(550));

      final allocations = provider.getAllocatedSavings();
      // Dream 2 index 0 (নতুন), Dream 1 index 1 (পুরনো)
      expect(allocations[1], equals(300)); // Dream 1 পূরণ
      expect(allocations[0], equals(250)); // Dream 2 ৫০% (২৫০/৫০০)
      expect(provider.hasUnachievedDream, isTrue);
    });

    test('NumberUtils.tryParse বাংলা ও ইংরেজি সংখ্যা সঠিকভাবে পার্স করে', () {
      expect(NumberUtils.tryParse('১০০'), equals(100));
      expect(NumberUtils.tryParse('২০০'), equals(200));
      expect(NumberUtils.tryParse('২৫০'), equals(250));
      expect(NumberUtils.tryParse('10000'), equals(10000));
      expect(NumberUtils.tryParse('abc'), isNull);
      expect(NumberUtils.tryParse(''), isNull);
    });

    test('addMoney অবৈধ মান (0 বা -50) গ্রহণ করে না এবং >10000 ক্যাপ করে', () async {
      expect(await provider.addMoney(0), isFalse);
      expect(await provider.addMoney(-50), isFalse);
      expect(provider.totalSavings, equals(0));

      expect(await provider.addMoney(15000), isTrue);
      expect(provider.totalSavings, equals(10000));
    });

    test('MoneySavingRecord.fromJson PostgreSQL numeric string সঠিকভাবে পার্স করে', () {
      final record = MoneySavingRecord.fromJson({
        'id': 'rec-1',
        'user_id': 'user-1',
        'amount': '100.00',
        'created_at': '2026-12-28T10:00:00Z',
      });
      expect(record.amount, equals(100.0));
      expect(record.id, equals('rec-1'));
      expect(record.userId, equals('user-1'));
    });
  });
}
