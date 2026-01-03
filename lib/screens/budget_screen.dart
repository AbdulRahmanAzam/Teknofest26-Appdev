



  // import 'package:flutter/material.dart';
  // import 'package:flutter/services.dart';
  // import 'package:flutter_screenutil/flutter_screenutil.dart';
  // import 'package:provider/provider.dart';
  // import '../providers/budget_provider.dart';
  // import '../providers/expense_provider.dart';

  // class BudgetScreen extends StatefulWidget {
  //   const BudgetScreen({super.key});

  //   @override
  //   State<BudgetScreen> createState() => _BudgetScreenState();
  // }

  // class _BudgetScreenState extends State<BudgetScreen> {
  //   late TextEditingController _budgetController;
  //   late TextEditingController _dailyLimitController;
  //   bool _hasChanges = false;
  //   bool _isSaving = false;

  //   @override
  //   void initState() {
  //     super.initState();
  //     _budgetController = TextEditingController();
  //     _dailyLimitController = TextEditingController();
      
  //     // Load initial values after the first frame
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       _loadInitialValues();
  //     });
  //   }

  //   void _loadInitialValues() {
  //     final budgetProvider = context. read<BudgetProvider>();
  //     _budgetController.text = budgetProvider.monthlyBudget > 0
  //         ? budgetProvider.monthlyBudget.toStringAsFixed(2)
  //         : '';
  //     _dailyLimitController. text = budgetProvider.dailyLimit > 0
  //         ? budgetProvider.dailyLimit.toStringAsFixed(2)
  //         : '';
      
  //     // Add listeners to detect changes
  //     _budgetController. addListener(_onFieldChanged);
  //     _dailyLimitController.addListener(_onFieldChanged);
  //   }

  //   void _onFieldChanged() {
  //     final budgetProvider = context.read<BudgetProvider>();
  //     final currentBudget = double.tryParse(_budgetController.text) ?? 0.0;
  //     final currentDaily = double.tryParse(_dailyLimitController.text) ?? 0.0;
      
  //     final hasChanges = currentBudget != budgetProvider.monthlyBudget ||
  //         currentDaily != budgetProvider.dailyLimit;
      
  //     if (hasChanges != _hasChanges) {
  //       setState(() => _hasChanges = hasChanges);
  //     }
  //   }

  //   @override
  //   void dispose() {
  //     _budgetController. removeListener(_onFieldChanged);
  //     _dailyLimitController.removeListener(_onFieldChanged);
  //     _budgetController.dispose();
  //     _dailyLimitController.dispose();
  //     super.dispose();
  //   }

  //   Future<void> _saveBudget() async {
  //     final budgetProvider = context.read<BudgetProvider>();
  //     final budgetValue = double.tryParse(_budgetController.text) ?? 0.0;
  //     final dailyValue = double.tryParse(_dailyLimitController.text) ?? 0.0;

  //     if (budgetValue < 0 || dailyValue < 0) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content:  const Text('Please enter valid positive numbers'),
  //           behavior: SnackBarBehavior.floating,
  //           backgroundColor: Colors.red. shade400,
  //         ),
  //       );
  //       return;
  //     }

  //     setState(() => _isSaving = true);

  //     try {
  //       await budgetProvider.setMonthlyBudget(budgetValue);
  //       await budgetProvider.setDailyLimit(dailyValue);

  //       setState(() {
  //         _hasChanges = false;
  //         _isSaving = false;
  //       });

  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             content:  Row(
  //               children: [
  //                 const Icon(Icons.check_circle, color: Colors.white),
  //                 SizedBox(width: 8.w),
  //                 const Text('Budget saved successfully!'),
  //               ],
  //             ),
  //             behavior: SnackBarBehavior.floating,
  //             backgroundColor: Colors.green.shade400,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(10.r),
  //             ),
  //           ),
  //         );
  //       }
  //     } catch (e) {
  //       setState(() => _isSaving = false);
  //       if (mounted) {
  //         ScaffoldMessenger. of(context).showSnackBar(
  //           SnackBar(
  //             content: Text('Error saving budget: $e'),
  //             behavior: SnackBarBehavior.floating,
  //             backgroundColor: Colors.red. shade400,
  //           ),
  //         );
  //       }
  //     }
  //   }

  //   @override
  //   Widget build(BuildContext context) {
  //     final theme = Theme.of(context);

  //     return Consumer2<BudgetProvider, ExpenseProvider>(
  //       builder: (context, budgetProvider, expenseProvider, _) {
  //         final totalExpenses = expenseProvider.totalExpenses;
  //         final remaining = budgetProvider.getRemainingBudget(totalExpenses);
  //         final isOverBudget = budgetProvider.isOverBudget(totalExpenses);
  //         final progress = budgetProvider. monthlyBudget > 0
  //             ? (totalExpenses / budgetProvider.monthlyBudget).clamp(0.0, 1.5)
  //             : 0.0;

  //         return Stack(
  //           children: [
  //             ListView(
  //               padding: EdgeInsets.fromLTRB(12.w, 12.h, 16.w, 100.h),
  //               children: [
  //                 // Budget Overview Card
  //                 _buildOverviewCard(
  //                   theme,
  //                   budgetProvider,
  //                   totalExpenses,
  //                   remaining,
  //                   isOverBudget,
  //                   progress,
  //                 ),
  //                 SizedBox(height: 24.h),

  //                 // Set Budget Section
  //                 _buildSectionTitle('Set Monthly Budget', Icons.account_balance_wallet_rounded),
  //                 SizedBox(height: 12.h),
  //                 _buildBudgetTextField(
  //                   controller: _budgetController,
  //                   hintText: 'Enter monthly budget (e.g., 500. 00)',
  //                   prefixIcon: Icons.attach_money_rounded,
  //                 ),
  //                 SizedBox(height:  24.h),

  //                 // Daily Limit Section
  //                 _buildSectionTitle('Daily Spending Limit', Icons.today_rounded),
  //                 SizedBox(height: 4.h),
  //                 Text(
  //                   'Optional - Get alerts when you exceed this limit',
  //                   style: TextStyle(
  //                     color: theme.colorScheme.outline,
  //                     fontSize: 12.sp,
  //                   ),
  //                 ),
  //                 SizedBox(height:  12.h),
  //                 _buildBudgetTextField(
  //                   controller: _dailyLimitController,
  //                   hintText: 'Enter daily limit (e.g., 20.00)',
  //                   prefixIcon: Icons.calendar_today_rounded,
  //                 ),
  //                 SizedBox(height:  32.h),

  //                 // Quick Budget Suggestions
  //                 _buildQuickBudgetSuggestions(budgetProvider),
  //                 SizedBox(height: 24.h),

  //                 // Tips Card
  //                 _buildTipsCard(theme),
  //               ],
  //             ),

  //             // Floating Save Button
  //             Positioned(
  //               bottom: 16.h,
  //               left: 16.w,
  //               right: 16.w,
  //               child: AnimatedOpacity(
  //                 opacity: 1.0,
  //                 duration: const Duration(milliseconds: 200),
  //                 child: Container(
  //                   decoration: BoxDecoration(
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: _hasChanges
  //                             ? theme.colorScheme.primary.withOpacity(0.3)
  //                             : Colors.black.withOpacity(0.1),
  //                         blurRadius:  20,
  //                         offset: const Offset(0, 8),
  //                       ),
  //                     ],
  //                   ),
  //                   child: FilledButton(
  //                     onPressed: _isSaving ? null : _saveBudget,
  //                     style:  FilledButton.styleFrom(
  //                       padding: EdgeInsets. symmetric(vertical: 16.h),
  //                       backgroundColor: _hasChanges
  //                           ? theme.colorScheme.primary
  //                           : theme.colorScheme.surfaceContainerHighest,
  //                       foregroundColor: _hasChanges
  //                           ? theme.colorScheme.onPrimary
  //                           : theme.colorScheme.outline,
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(16.r),
  //                       ),
  //                     ),
  //                     child:  _isSaving
  //                         ?  SizedBox(
  //                             height: 20.h,
  //                             width: 20.w,
  //                             child: CircularProgressIndicator(
  //                               strokeWidth: 2,
  //                               color: theme.colorScheme.onPrimary,
  //                             ),
  //                           )
  //                         :  Row(
  //                             mainAxisAlignment:  MainAxisAlignment.center,
  //                             children: [
  //                               Icon(
  //                                 _hasChanges ? Icons.save_rounded : Icons.check_rounded,
  //                                 size:  20.sp,
  //                               ),
  //                               SizedBox(width: 8.w),
  //                               Text(
  //                                 _hasChanges ?  'Save Budget' : 'Budget Saved',
  //                                 style: TextStyle(
  //                                   fontSize: 16.sp,
  //                                   fontWeight: FontWeight.w600,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         );
  //       },
  //     );
  //   }

  //   Widget _buildOverviewCard(
  //     ThemeData theme,
  //     BudgetProvider budgetProvider,
  //     double totalExpenses,
  //     double remaining,
  //     bool isOverBudget,
  //     double progress,
  //   ) {
  //     return Card(
  //       elevation: 0,
  //       shape: RoundedRectangleBorder(
  //         borderRadius:  BorderRadius.circular(20.r),
  //         side: BorderSide(
  //           color: isOverBudget
  //               ? Colors.red.withOpacity(0.3)
  //               : theme.colorScheme.outline. withOpacity(0.1),
  //         ),
  //       ),
  //       child: Container(
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(20.r),
  //           gradient: isOverBudget
  //               ? LinearGradient(
  //                   colors: [
  //                     Colors.red.withOpacity(0.05),
  //                     Colors.red. withOpacity(0.1),
  //                   ],
  //                   begin: Alignment.topLeft,
  //                   end: Alignment. bottomRight,
  //                 )
  //               : null,
  //         ),
  //         padding: EdgeInsets.all(10.w),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Row(
  //               children: [
  //                 Container(
  //                   padding: EdgeInsets.all(10.w),
  //                   decoration: BoxDecoration(
  //                     color: isOverBudget
  //                         ?  Colors.red.withOpacity(0.1)
  //                         :  theme.colorScheme.primaryContainer,
  //                     borderRadius:  BorderRadius.circular(12.r),
  //                   ),
  //                   child: Icon(
  //                     isOverBudget
  //                         ? Icons.warning_rounded
  //                         : Icons.account_balance_wallet_rounded,
  //                     color: isOverBudget
  //                         ? Colors.red
  //                         : theme.colorScheme.primary,
  //                     size: 24.sp,
  //                   ),
  //                 ),
  //                 SizedBox(width: 12.w),
  //                 Expanded(
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Text(
  //                         isOverBudget ?  'Over Budget!' : 'Budget Overview',
  //                         style: TextStyle(
  //                           fontSize: 18.sp,
  //                           fontWeight: FontWeight.bold,
  //                           color: isOverBudget ?  Colors.red : null,
  //                         ),
  //                       ),
  //                       if (budgetProvider.monthlyBudget > 0)
  //                         Text(
  //                           'Monthly limit: \$${budgetProvider.monthlyBudget.toStringAsFixed(2)}',
  //                           style: TextStyle(
  //                             color: theme.colorScheme.outline,
  //                             fontSize: 12.sp,
  //                           ),
  //                         ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             SizedBox(height: 20.h),
  //             if (budgetProvider.monthlyBudget > 0) ...[
  //               // Progress Bar
  //               Stack(
  //                 children: [
  //                   ClipRRect(
  //                     borderRadius: BorderRadius.circular(8.r),
  //                     child: LinearProgressIndicator(
  //                       value: progress. clamp(0.0, 1.0),
  //                       minHeight: 14.h,
  //                       backgroundColor: theme.colorScheme.surfaceContainerHighest,
  //                       valueColor: AlwaysStoppedAnimation(
  //                         isOverBudget ?  Colors.red : theme.colorScheme.primary,
  //                       ),
  //                     ),
  //                   ),
  //                   Positioned. fill(
  //                     child: Center(
  //                       child: Text(
  //                         '${(progress * 100).toStringAsFixed(0)}%',
  //                         style: TextStyle(
  //                           fontSize: 10.sp,
  //                           fontWeight: FontWeight.bold,
  //                           color: progress > 0.5 ? Colors.white : theme.colorScheme.onSurface,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               SizedBox(height:  20.h),
  //               // Stats Row
  //               Row(
  //                 children:  [
  //                   Expanded(
  //                     child: _buildStatItem(
  //                       theme,
  //                       'Spent',
  //                       '\$${totalExpenses.toStringAsFixed(2)}',
  //                       Icons.arrow_upward_rounded,
  //                       Colors.orange,
  //                     ),
  //                   ),
  //                   Container(
  //                     width: 1,
  //                     height: 50.h,
  //                     color: theme.colorScheme.outline. withOpacity(0.2),
  //                   ),
  //                   Expanded(
  //                     child:  _buildStatItem(
  //                       theme,
  //                       isOverBudget ? 'Over by' : 'Remaining',
  //                       '\$${remaining.abs().toStringAsFixed(2)}',
  //                       isOverBudget ? Icons.trending_up_rounded : Icons.trending_down_rounded,
  //                       isOverBudget ? Colors.red : Colors.green,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ] else
  //               Container(
  //                 padding: EdgeInsets.all(16.w),
  //                 decoration: BoxDecoration(
  //                   color: theme.colorScheme. surfaceContainerHighest. withOpacity(0.5),
  //                   borderRadius: BorderRadius.circular(12.r),
  //                 ),
  //                 child: Row(
  //                   mainAxisAlignment:  MainAxisAlignment.center,
  //                   children: [
  //                     Icon(
  //                       Icons.info_outline_rounded,
  //                       color: theme.colorScheme.outline,
  //                       size: 20.sp,
  //                     ),
  //                     SizedBox(width:  2.w),
  //                     Text(
  //                       'Set a budget below to start tracking',
  //                       style: TextStyle(
  //                         color: theme.colorScheme.outline,
  //                         fontSize: 12.sp,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }

  //   Widget _buildStatItem(
  //     ThemeData theme,
  //     String label,
  //     String value,
  //     IconData icon,
  //     Color color,
  //   ) {
  //     return Column(
  //       children:  [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Icon(icon, size: 14.sp, color: color),
  //             SizedBox(width: 4.w),
  //             Text(
  //               label,
  //               style:  TextStyle(
  //                 color: theme.colorScheme.outline,
  //                 fontSize: 12.sp,
  //               ),
  //             ),
  //           ],
  //         ),
  //         SizedBox(height: 4.h),
  //         Text(
  //           value,
  //           style: TextStyle(
  //             fontSize: 22.sp,
  //             fontWeight: FontWeight.bold,
  //             color: color,
  //           ),
  //         ),
  //       ],
  //     );
  //   }

  //   Widget _buildSectionTitle(String title, IconData icon) {
  //     final theme = Theme.of(context);
  //     return Row(
  //       children: [
  //         Icon(icon, size: 20.sp, color: theme.colorScheme.primary),
  //         SizedBox(width: 8.w),
  //         Text(
  //           title,
  //           style: TextStyle(
  //             fontSize: 16.sp,
  //             fontWeight: FontWeight.w600,
  //           ),
  //         ),
  //       ],
  //     );
  //   }

  //   Widget _buildBudgetTextField({
  //     required TextEditingController controller,
  //     required String hintText,
  //     required IconData prefixIcon,
  //   }) {
  //     final theme = Theme.of(context);
  //     return TextField(
  //       controller: controller,
  //       decoration: InputDecoration(
  //         hintText: hintText,
  //         prefixIcon: Icon(prefixIcon),
  //         prefixText: '\$ ',
  //         prefixStyle: TextStyle(
  //           fontSize: 16.sp,
  //           fontWeight: FontWeight.w600,
  //           color: theme.colorScheme. onSurface,
  //         ),
  //         border: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(16.r),
  //           borderSide: BorderSide. none,
  //         ),
  //         filled: true,
  //         fillColor:  theme.colorScheme.surfaceContainerHighest. withOpacity(0.5),
  //         contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
  //       ),
  //       keyboardType: const TextInputType.numberWithOptions(decimal: true),
  //       inputFormatters: [
  //         FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
  //       ],
  //       style: TextStyle(
  //         fontSize: 18.sp,
  //         fontWeight: FontWeight.w600,
  //       ),
  //     );
  //   }

  //   Widget _buildQuickBudgetSuggestions(BudgetProvider budgetProvider) {
  //     final theme = Theme.of(context);
  //     final suggestions = [100.0, 250.0, 500.0, 1000.0];

  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           'Quick Set Budget',
  //           style: TextStyle(
  //             fontSize: 14.sp,
  //             fontWeight: FontWeight.w500,
  //             color: theme.colorScheme.outline,
  //           ),
  //         ),
  //         SizedBox(height: 12.h),
  //         Wrap(
  //           spacing: 8.w,
  //           runSpacing: 8.h,
  //           children: suggestions.map((amount) {
  //             final isSelected = budgetProvider.monthlyBudget == amount;
  //             return GestureDetector(
  //               onTap: () {
  //                 _budgetController.text = amount.toStringAsFixed(2);
  //               },
  //               child: AnimatedContainer(
  //                 duration: const Duration(milliseconds: 200),
  //                 padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
  //                 decoration: BoxDecoration(
  //                   color:  isSelected
  //                       ? theme. colorScheme.primary
  //                       : theme.colorScheme.surfaceContainerHighest,
  //                   borderRadius: BorderRadius.circular(12.r),
  //                   border: Border.all(
  //                     color: isSelected
  //                         ? theme.colorScheme.primary
  //                         : theme.colorScheme.outline.withOpacity(0.2),
  //                   ),
  //                 ),
  //                 child: Text(
  //                   '\$${amount.toStringAsFixed(0)}',
  //                   style: TextStyle(
  //                     fontSize: 14.sp,
  //                     fontWeight: FontWeight.w600,
  //                     color: isSelected
  //                         ? theme.colorScheme. onPrimary
  //                         :  theme.colorScheme.onSurface,
  //                   ),
  //                 ),
  //               ),
  //             );
  //           }).toList(),
  //         ),
  //       ],
  //     );
  //   }

  //   Widget _buildTipsCard(ThemeData theme) {
  //     return Card(
  //       elevation: 0,
  //       color: theme.colorScheme.secondaryContainer. withOpacity(0.5),
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(16.r),
  //       ),
  //       child: Padding(
  //         padding: EdgeInsets.all(16.w),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment. start,
  //           children: [
  //             Row(
  //               children: [
  //                 Container(
  //                   padding: EdgeInsets.all(8.w),
  //                   decoration: BoxDecoration(
  //                     color: theme.colorScheme.secondary. withOpacity(0.2),
  //                     borderRadius: BorderRadius.circular(10.r),
  //                   ),
  //                   child: Text('💡', style: TextStyle(fontSize: 18.sp)),
  //                 ),
  //                 SizedBox(width: 12.w),
  //                 Text(
  //                   'Budget Tips',
  //                   style: TextStyle(
  //                     fontSize: 16.sp,
  //                     fontWeight: FontWeight.bold,
  //                     color: theme.colorScheme. onSecondaryContainer,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             SizedBox(height: 16.h),
  //             _buildTipItem(
  //               theme,
  //               '50/30/20 Rule',
  //               '50% needs, 30% wants, 20% savings',
  //               '📊',
  //             ),
  //             SizedBox(height: 12.h),
  //             _buildTipItem(
  //               theme,
  //               'Track Everything',
  //               'Even small purchases add up over time',
  //               '📝',
  //             ),
  //             SizedBox(height: 12.h),
  //             _buildTipItem(
  //               theme,
  //               'Weekly Review',
  //               'Check your spending every week',
  //               '📅',
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }

  //   Widget _buildTipItem(ThemeData theme, String title, String subtitle, String emoji) {
  //     return Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(emoji, style: TextStyle(fontSize:  16.sp)),
  //         SizedBox(width:  12.w),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 title,
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.w600,
  //                   fontSize: 13.sp,
  //                   color: theme.colorScheme.onSecondaryContainer,
  //                 ),
  //               ),
  //               Text(
  //                 subtitle,
  //                 style: TextStyle(
  //                   fontSize: 12.sp,
  //                   color: theme.colorScheme.onSecondaryContainer.withOpacity(0.7),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  // }








import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _budgetController;
  late TextEditingController _dailyLimitController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _hasChanges = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _budgetController = TextEditingController();
    _dailyLimitController = TextEditingController();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve:  Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialValues();
    });
  }

  void _loadInitialValues() {
    final budgetProvider = context. read<BudgetProvider>();
    _budgetController.text = budgetProvider.monthlyBudget > 0
        ? budgetProvider.monthlyBudget.toStringAsFixed(2)
        : '';
    _dailyLimitController.text = budgetProvider.dailyLimit > 0
        ? budgetProvider.dailyLimit.toStringAsFixed(2)
        : '';

    _budgetController.addListener(_onFieldChanged);
    _dailyLimitController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    final budgetProvider = context.read<BudgetProvider>();
    final currentBudget = double.tryParse(_budgetController.text) ?? 0.0;
    final currentDaily = double.tryParse(_dailyLimitController.text) ?? 0.0;

    final hasChanges = currentBudget != budgetProvider.monthlyBudget ||
        currentDaily != budgetProvider.dailyLimit;

    if (hasChanges != _hasChanges) {
      setState(() => _hasChanges = hasChanges);
    }
  }

  @override
  void dispose() {
    _budgetController. removeListener(_onFieldChanged);
    _dailyLimitController.removeListener(_onFieldChanged);
    _budgetController.dispose();
    _dailyLimitController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    _animationController.forward().then((_) => _animationController.reverse());

    final budgetProvider = context. read<BudgetProvider>();
    final budgetValue = double.tryParse(_budgetController.text) ?? 0.0;
    final dailyValue = double.tryParse(_dailyLimitController.text) ?? 0.0;

    if (budgetValue < 0 || dailyValue < 0) {
      _showSnackBar('Please enter valid positive numbers', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await budgetProvider.setMonthlyBudget(budgetValue);
      await budgetProvider.setDailyLimit(dailyValue);

      setState(() {
        _hasChanges = false;
        _isSaving = false;
      });

      if (mounted) {
        _showSnackBar('Budget saved successfully!  🎉', isError:  false);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        _showSnackBar('Error saving budget: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                message,
                style:  TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red. shade400 : const Color(0xFF4CAF50),
        shape: RoundedRectangleBorder(
          borderRadius:  BorderRadius.circular(12.r),
        ),
        margin: EdgeInsets.all(16.w),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Consumer2<BudgetProvider, ExpenseProvider>(
      builder: (context, budgetProvider, expenseProvider, _) {
        final totalExpenses = expenseProvider.totalExpenses;
        final remaining = budgetProvider.getRemainingBudget(totalExpenses);
        final isOverBudget = budgetProvider.isOverBudget(totalExpenses);
        final progress = budgetProvider. monthlyBudget > 0
            ? (totalExpenses / budgetProvider.monthlyBudget)
            : 0.0;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment. bottomCenter,
              colors: isDark
                  ? [
                      const Color(0xFF1a1a2e),
                      const Color(0xFF16213e),
                    ]
                  : [
                      const Color(0xFFF8F9FF),
                      Colors.white,
                    ],
            ),
          ),
          child: Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      isTablet ? 32.w : 20.w,
                      16.h,
                      isTablet ? 32.w : 20.w,
                      120.h,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Header Section
                        _buildHeader(theme, isDark),
                        SizedBox(height: 24.h),

                        // Budget Overview Card
                        _buildOverviewCard(
                          theme,
                          isDark,
                          budgetProvider,
                          totalExpenses,
                          remaining,
                          isOverBudget,
                          progress,
                        ),
                        SizedBox(height:  28.h),

                        // Input Section
                        _buildInputSection(theme, isDark, isTablet),
                        SizedBox(height: 28.h),

                        // Quick Budget Section
                        _buildQuickBudgetSection(theme, isDark, budgetProvider),
                        SizedBox(height: 28.h),

                        // Tips Section
                        _buildTipsSection(theme, isDark),
                      ]),
                    ),
                  ),
                ],
              ),

              // Floating Save Button
              _buildSaveButton(theme, isDark),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius. circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF667eea).withOpacity(0.3),
                    blurRadius:  12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 28.sp,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment. start,
                children: [
                  Text(
                    'Budget Manager',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    'Set and track your spending limits',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard(
    ThemeData theme,
    bool isDark,
    BudgetProvider budgetProvider,
    double totalExpenses,
    double remaining,
    bool isOverBudget,
    double progress,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: isOverBudget
            ? LinearGradient(
                colors: [
                  Colors.red.shade400,
                  Colors.red.shade600,
                ],
                begin:  Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin:  Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: (isOverBudget ?  Colors.red : const Color(0xFF667eea))
                .withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children:  [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.white. withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        isOverBudget
                            ? Icons.warning_rounded
                            : Icons.trending_up_rounded,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      isOverBudget ? 'Over Budget!' : 'Monthly Overview',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                if (budgetProvider.monthlyBudget > 0)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      '${(progress * 100).clamp(0, 999).toStringAsFixed(0)}%',
                      style:  TextStyle(
                        fontSize:  12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors. white,
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(height: 24.h),

            if (budgetProvider.monthlyBudget > 0) ...[
              // Main Amount
              Text(
                '\$${totalExpenses.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 42.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'of \$${budgetProvider.monthlyBudget.toStringAsFixed(2)} budget',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),

              SizedBox(height: 20.h),

              // Progress Bar
              Stack(
                children: [
                  Container(
                    height:  10.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress. clamp(0.0, 1.0),
                    child: Container(
                      height: 10.h,
                      decoration: BoxDecoration(
                        color: Colors. white,
                        borderRadius: BorderRadius.circular(5.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.5),
                            blurRadius:  6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: _buildOverviewStat(
                      'Remaining',
                      '\$${remaining.abs().toStringAsFixed(2)}',
                      isOverBudget
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40.h,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  Expanded(
                    child:  _buildOverviewStat(
                      'Daily Avg',
                      '\$${_calculateDailyAverage(totalExpenses).toStringAsFixed(2)}',
                      Icons.calendar_today_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40.h,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  Expanded(
                    child: _buildOverviewStat(
                      'Days Left',
                      '${_getDaysRemaining()}',
                      Icons.timer_rounded,
                    ),
                  ),
                ],
              ),
            ] else ...[
              // No Budget Set State
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors. white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color:  Colors.white,
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No Budget Set',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight:  FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Enter an amount below to start tracking',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white. withOpacity(0.8), size: 16.sp),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize:  11.sp,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection(ThemeData theme, bool isDark, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Your Limits',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white :  Colors.black87,
          ),
        ),
        SizedBox(height: 16.h),

        // Budget Input Card
        _buildInputCard(
          theme,
          isDark,
          controller: _budgetController,
          title: 'Monthly Budget',
          subtitle: 'Total spending limit for this month',
          icon: Icons.account_balance_wallet_rounded,
          iconColor: const Color(0xFF667eea),
          hintText: '0.00',
        ),

        SizedBox(height: 16.h),

        // Daily Limit Input Card
        _buildInputCard(
          theme,
          isDark,
          controller:  _dailyLimitController,
          title: 'Daily Limit',
          subtitle: 'Maximum daily spending (optional)',
          icon: Icons. today_rounded,
          iconColor:  const Color(0xFF4CAF50),
          hintText: '0.00',
        ),
      ],
    );
  }

  Widget _buildInputCard(
    ThemeData theme,
    bool isDark, {
    required TextEditingController controller,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String hintText,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2a2a4a) : Colors.white,
        borderRadius: BorderRadius. circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 :  0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color:  iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: iconColor, size: 22.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:  TextStyle(
                        fontSize:  16.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDark ?  Colors.white54 : Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black. withOpacity(0.05),
              ),
            ),
            child: TextField(
              controller: controller,
              keyboardType: 
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style:  TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: isDark ?  Colors.white : Colors.black87,
              ),
              decoration:  InputDecoration(
                prefixIcon:  Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 8.w),
                  child: Text(
                    '\$',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white24 : Colors.black26,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets. symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickBudgetSection(
    ThemeData theme,
    bool isDark,
    BudgetProvider budgetProvider,
  ) {
    final suggestions = [50.0, 100.0, 250.0, 500.0, 750.0, 1000.0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.bolt_rounded,
              color: Colors.amber,
              size: 22.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'Quick Set',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: isDark ?  Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: suggestions.map((amount) {
            final isSelected =
                _budgetController.text == (amount as double).toStringAsFixed(2);
            return GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _budgetController.text = (amount as double).toStringAsFixed(2);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 12.h,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : isDark
                          ? const Color(0xFF2a2a4a)
                          : Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.black.withOpacity(0.08),
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF667eea).withOpacity(0.3),
                            blurRadius:  8,
                            offset:  const Offset(0, 4),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius:  8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child:  Text(
                  '\$${amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : isDark
                            ? Colors.white70
                            : Colors.black87,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTipsSection(ThemeData theme, bool isDark) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:  isDark
              ? [const Color(0xFF2a3a5a), const Color(0xFF1a2a4a)]
              : [const Color(0xFFFFF8E1), const Color(0xFFFFECB3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('💡', style: TextStyle(fontSize: 24.sp)),
              SizedBox(width:  12.w),
              Text(
                'Smart Tips',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight:  FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildTipRow(
            '📊',
            '50/30/20 Rule',
            'Needs 50%, Wants 30%, Savings 20%',
            isDark,
          ),
          SizedBox(height: 12.h),
          _buildTipRow(
            '📝',
            'Track Everything',
            'Small purchases add up quickly',
            isDark,
          ),
          SizedBox(height: 12.h),
          _buildTipRow(
            '🎯',
            'Set Realistic Goals',
            'Start small and adjust monthly',
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildTipRow(
    String emoji,
    String title,
    String subtitle,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: TextStyle(fontSize:  18.sp)),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:  TextStyle(
                  fontSize:  14.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(ThemeData theme, bool isDark) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment. bottomCenter,
            colors: isDark
                ? [
                    Colors.transparent,
                    const Color(0xFF16213e).withOpacity(0.8),
                    const Color(0xFF16213e),
                  ]
                : [
                    Colors.transparent,
                    Colors.white. withOpacity(0.8),
                    Colors.white,
                  ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: ScaleTransition(
          scale:  _scaleAnimation,
          child: GestureDetector(
            onTap: _isSaving ? null : _saveBudget,
            child:  AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(vertical: 18.h),
              decoration: BoxDecoration(
                gradient: _hasChanges
                    ? const LinearGradient(
                        colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                      )
                    : LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF3a3a5a), const Color(0xFF2a2a4a)]
                            : [const Color(0xFFE8E8E8), const Color(0xFFD8D8D8)],
                      ),
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: _hasChanges
                    ? [
                        BoxShadow(
                          color: const Color(0xFF667eea).withOpacity(0.4),
                          blurRadius:  20,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: _isSaving
                    ? SizedBox(
                        height: 24.h,
                        width: 24.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _hasChanges
                                ? Icons.save_rounded
                                : Icons. check_circle_rounded,
                            color: _hasChanges
                                ? Colors.white
                                : isDark
                                    ? Colors.white54
                                    : Colors.black45,
                            size: 22.sp,
                          ),
                          SizedBox(width:  10.w),
                          Text(
                            _hasChanges ?  'Save Budget' : 'All Saved',
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w600,
                              color: _hasChanges
                                  ? Colors.white
                                  : isDark
                                      ? Colors.white54
                                      : Colors.black45,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _calculateDailyAverage(double totalExpenses) {
    final now = DateTime.now();
    final daysPassed = now.day;
    return daysPassed > 0 ? totalExpenses / daysPassed : 0;
  }

  int _getDaysRemaining() {
    final now = DateTime. now();
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    return lastDay - now.day;
  }
}