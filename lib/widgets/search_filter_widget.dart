import 'package:flutter/material.dart' ;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class SearchFilterWidget extends StatelessWidget {
  const SearchFilterWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              // Search Bar
              TextField(
                onChanged: provider.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search expenses...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: provider.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => provider.setSearchQuery(''),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
             
              // Filter Chips
              // SizedBox(
              //   height: 40.h,
              //   child: ListView(
              //     scrollDirection: Axis.horizontal,
              //     children: [
              //       FilterChip(
              //         label: const Text('All'),
              //         selected: provider.filterCategory == null,
              //         onSelected: (_) => provider.setFilterCategory(null),
              //       ),
              //       SizedBox(width: 8.w),
              //       ...Category.values.map((category) {
              //         return Padding(
              //           padding: EdgeInsets.only(right: 8.w),
              //           child: FilterChip(
              //             label: Text('${category.icon} ${category.name}'),
              //             selected: provider.filterCategory == category,
              //             onSelected: (_) => provider.setFilterCategory(
              //               provider.filterCategory == category ? null : category,
              //             ),
              //           ),
              //         );
              //       }),
              //     ],
              //   ),
              // ),
            ],
          ),
        );
      },
    );
  }
}
