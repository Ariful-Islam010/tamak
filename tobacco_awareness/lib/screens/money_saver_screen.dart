import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/money_saver_provider.dart';
import '../providers/gamification_provider.dart';
import '../utils/number_utils.dart';

class MoneySaverScreen extends ConsumerStatefulWidget {
  const MoneySaverScreen({super.key});

  @override
  ConsumerState<MoneySaverScreen> createState() => _MoneySaverScreenState();
}

class _MoneySaverScreenState extends ConsumerState<MoneySaverScreen> {

  void _showAddDreamDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.stars_rounded, color: AppTheme.primaryBlue, size: 26),
              SizedBox(width: 8),
              Text("নতুন স্বপ্ন যোগ করুন"),
            ],
          ),
          content: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "স্বপ্নের নাম",
                    hintText: "যেমন: সাইকেল বা হাতঘড়ি",
                    prefixIcon: Icon(Icons.drive_file_rename_outline),
                  ),
                  validator: (val) {
                    final text = val?.trim() ?? "";
                    if (text.isEmpty) {
                      return "স্বপ্নের নাম প্রদান করা আবশ্যক!";
                    }
                    if (text.length < 2 || text.length > 30) {
                      return "স্বপ্নের নাম ২ থেকে ৩০ অক্ষরের মধ্যে হতে হবে!";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "লক্ষ্য পরিমাণ (৳৫ - ৳১০,০০০)",
                    hintText: "যেমন: ৫০০ বা 1000",
                    prefixText: "৳ ",
                    prefixIcon: Icon(Icons.savings_outlined),
                  ),
                  validator: (val) {
                    final text = val?.trim() ?? "";
                    if (text.isEmpty) {
                      return "টাকার পরিমাণ প্রদান করুন!";
                    }
                    final amount = NumberUtils.tryParse(text);
                    if (amount == null || amount < 5 || amount > 10000) {
                      return "৫ টাকা থেকে সর্বোচ্চ ১০,০০০ টাকার মধ্যে হতে হবে!";
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("বাতিল", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final title = titleController.text.trim();
                final int amount = NumberUtils.tryParse(amountController.text.trim())!;

                final success = await ref.read(moneySaverProvider).addDream(title, amount, AppTheme.primaryBlue);
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
                if (mounted && !success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("পূর্বের স্বপ্নটি পূরণ না হওয়া পর্যন্ত নতুন স্বপ্ন যোগ করা যাবে না।"),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              },
              child: const Text("যোগ করুন"),
            ),
          ],
        );
      },
    );
  }

  void _showAddMoneyDialog() {
    final TextEditingController amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.add_card_rounded, color: AppTheme.primaryGreen, size: 26),
              SizedBox(width: 8),
              Text("টাকা যোগ করুন"),
            ],
          ),
          content: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "জমানো টাকা (৳১ - ৳১০,০০০)",
                hintText: "যেমন: ৫০ বা 100",
                prefixText: "৳ ",
                prefixIcon: Icon(Icons.attach_money),
              ),
              validator: (val) {
                final text = val?.trim() ?? "";
                if (text.isEmpty) {
                  return "টাকার পরিমাণ প্রদান করুন!";
                }
                final amount = NumberUtils.tryParse(text);
                if (amount == null || amount <= 0 || amount > 10000) {
                  return "সঠিক পরিমাণ টাইপ করুন (১ থেকে সর্বোচ্চ ১০,০০০ টাকা)!";
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("বাতিল", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final int amount = NumberUtils.tryParse(amountController.text.trim())!;
                final success = await ref.read(moneySaverProvider).addMoney(amount);
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
                if (mounted) {
                  if (success) {
                    ref.read(gamificationProvider).loadGamificationData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("৳${NumberUtils.toBengali(amount)} টাকা সফলভাবে যোগ করা হয়েছে! 🎯"),
                        backgroundColor: AppTheme.primaryGreen,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("আজকের জন্য টাকা যোগ করা হয়ে গেছে!"),
                        backgroundColor: AppTheme.errorColor,
                      ),
                    );
                  }
                }
              },
              child: const Text("যোগ করুন"),
            ),
          ],
        );
      },
    );
  }

  void _showMustAddDreamFirstDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.stars_rounded, color: AppTheme.accentOrange, size: 28),
            SizedBox(width: 8),
            Text("আগে স্বপ্ন যোগ করুন"),
          ],
        ),
        content: const Text(
          "টাকা জমানো শুরু করার আগে একটি লক্ষ্য বা স্বপ্ন সেট করুন!\n\nস্বপ্ন তৈরি হলে প্রতিদিনের বাঁচানো টাকা সেই স্বপ্ন পূরণে জমা হবে।",
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("বাতিল", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _showAddDreamDialog();
            },
            child: const Text("প্রথম স্বপ্ন যোগ করুন"),
          ),
        ],
      ),
    );
  }

  void _showUnachievedDreamDialog(MoneySaverProvider moneyProvider) {
    final allocations = moneyProvider.getAllocatedSavings();
    String currentDreamTitle = "বর্তমান স্বপ্ন";
    int remainingTk = 0;
    for (int i = 0; i < moneyProvider.dreams.length; i++) {
      final target = moneyProvider.dreams[i]["target"] as int? ?? 0;
      if (allocations[i] < target) {
        currentDreamTitle = moneyProvider.dreams[i]["title"] as String? ?? "বর্তমান স্বপ্ন";
        remainingTk = target - allocations[i];
        break;
      }
    }
    final remainingStr = NumberUtils.toBengali(remainingTk);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.primaryBlue, size: 28),
            SizedBox(width: 8),
            Text("আগের স্বপ্ন পূরণ করুন"),
          ],
        ),
        content: Text(
          "আপনার '$currentDreamTitle' স্বপ্নটি পূরণ হতে এখনো ৳$remainingStr বাকি আছে।\n\nস্বপ্নটি সম্পূর্ণ পূরণ হলে আপনি পরবর্তী নতুন স্বপ্ন যোগ করতে পারবেন!",
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("ঠিক আছে"),
          ),
          if (!moneyProvider.hasAddedMoneyToday)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _showAddMoneyDialog();
              },
              child: const Text("টাকা যোগ করুন"),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moneyProvider = ref.watch(moneySaverProvider);
    // English numerals to Bengali
    final String savingsStr = moneyProvider.totalSavings.toString()
        .replaceAll('0', '০').replaceAll('1', '১').replaceAll('2', '২')
        .replaceAll('3', '৩').replaceAll('4', '৪').replaceAll('5', '৫')
        .replaceAll('6', '৬').replaceAll('7', '৭').replaceAll('8', '৮')
        .replaceAll('9', '৯');

    return Scaffold(
      backgroundColor: const Color(0xFF3EA74D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3EA74D),
        foregroundColor: Colors.white,
        title: const Text("টাকা সেভার", style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Savings Dashboard
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
              ),
              child: Column(
                children: [
                  const Icon(Icons.savings, color: AppTheme.white, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    "মোট সঞ্চয়",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.white.withValues(alpha: 0.8),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "৳$savingsStr",
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          color: AppTheme.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (moneyProvider.dreams.isEmpty) {
                        _showMustAddDreamFirstDialog();
                      } else if (moneyProvider.hasAddedMoneyToday) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("আজকের জন্য টাকা যোগ করা হয়ে গেছে! আগামীকাল আবার যোগ করতে পারবেন।"),
                            backgroundColor: AppTheme.errorColor,
                          ),
                        );
                      } else {
                        _showAddMoneyDialog();
                      }
                    },
                    icon: Icon(
                      Icons.add,
                      color: moneyProvider.hasAddedMoneyToday ? Colors.grey : AppTheme.primaryGreen,
                    ),
                    label: Text(
                      "যোগ করুন",
                      style: TextStyle(
                        color: moneyProvider.hasAddedMoneyToday ? Colors.grey : AppTheme.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.white,
                      foregroundColor: moneyProvider.hasAddedMoneyToday ? Colors.grey : AppTheme.primaryGreen,
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Wishlist Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "আমার স্বপ্ন",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, color: Colors.white),
                ),
                TextButton.icon(
                  onPressed: () {
                    if (moneyProvider.hasUnachievedDream) {
                      _showUnachievedDreamDialog(moneyProvider);
                    } else {
                      _showAddDreamDialog();
                    }
                  },
                  icon: Icon(
                    Icons.add,
                    color: moneyProvider.hasUnachievedDream ? Colors.white54 : Colors.white,
                  ),
                  label: Text(
                    "নতুন স্বপ্ন",
                    style: TextStyle(
                      color: moneyProvider.hasUnachievedDream ? Colors.white54 : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (moneyProvider.dreams.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.stars_rounded, color: Colors.white, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      "কোনো স্বপ্ন যোগ করা নেই",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "ধূমপান ছেড়ে আপনি কী অর্জন করতে চান? টাকা জমানো শুরু করতে প্রথমে আপনার স্বপ্নটি যোগ করুন!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _showAddDreamDialog,
                      icon: const Icon(Icons.add, color: AppTheme.primaryGreen),
                      label: const Text(
                        "প্রথম স্বপ্ন যোগ করুন",
                        style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(moneyProvider.dreams.length, (index) {
                final dream = moneyProvider.dreams[index];
                final allocatedSavings = moneyProvider.getAllocatedSavings()[index];
                return _buildWishlistCard(
                  context,
                  index,
                  dream["title"],
                  dream["icon"],
                  dream["target"],
                  dream["color"],
                  allocatedSavings,
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildWishlistCard(BuildContext context, int index, String title, IconData icon, int targetAmount, Color color, int allocatedSavings) {
    double progress = 0.0;
    if (targetAmount > 0) {
      progress = allocatedSavings / targetAmount;
      if (progress.isNaN || progress.isInfinite || progress < 0.0) {
        progress = 0.0;
      } else if (progress > 1.0) {
        progress = 1.0;
      }
    }
    bool isCompleted = targetAmount > 0 && allocatedSavings >= targetAmount;

    final String targetStr = targetAmount.toString()
        .replaceAll('0', '০').replaceAll('1', '১').replaceAll('2', '২')
        .replaceAll('3', '৩').replaceAll('4', '৪').replaceAll('5', '৫')
        .replaceAll('6', '৬').replaceAll('7', '৭').replaceAll('8', '৮')
        .replaceAll('9', '৯');
    final String currentStr = allocatedSavings.toString()
        .replaceAll('0', '০').replaceAll('1', '১').replaceAll('2', '২')
        .replaceAll('3', '৩').replaceAll('4', '৪').replaceAll('5', '৫')
        .replaceAll('6', '৬').replaceAll('7', '৭').replaceAll('8', '৮')
        .replaceAll('9', '৯');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted ? AppTheme.primaryGreen : Colors.grey.withValues(alpha: 0.1),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      isCompleted ? "লক্ষ্য অর্জিত!" : "৳$currentStr / ৳$targetStr",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isCompleted ? AppTheme.primaryGreen : AppTheme.textLight,
                            fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                          ),
                    ),
                  ],
                ),
              ),
              if (isCompleted)
                const Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 28),
                ),
            ],
          ),
          if (!isCompleted) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: color.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
