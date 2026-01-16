# Student Expense Tracker
A practical mobile application for university students to record, categorize, and analyze their expenses while tracking a monthly budget.
## Framework & Language
- **Framework:** Flutter
- **Language:** Dart
- **Minimum SDK:** 3.10.4
## Features
### Core Features
- ✅ Add expense with title, amount, category, and date
- ✅ Input validation (no empty title, no negative/zero amount)
- ✅ 5 Categories: Food, Transport, Education, Entertainment, Other
- ✅ Scrollable expense list ordered by most recent date
- ✅ Edit and Delete expenses (with confirmation)
- ✅ Real-time UI updates
### Budget & Summary
- ✅ Monthly budget setting
- ✅ Remaining balance calculation
- ✅ Overspending indicator (color change + warning)
- ✅ Monthly expense summary
- ✅ Category-wise breakdown
### Technical
- ✅ Local SQLite/Hive persistence
- ✅ Offline support
- ✅ No crashes on empty data or invalid input
### Bonus Features
- ✅ Pie chart for visual spending analysis
- ✅ Search and filter expenses
- ✅ Dark mode support
- ✅ Daily spending limit
## Packages Used
- `provider` - State management
- `hive` & `hive_flutter` - Local data persistence
- `flutter_screenutil` - Responsive UI
- `google_fonts` - Typography
## Project Structure
```
lib/
├── main.dart
├── models/
│   └── expense.dart
├── providers/
│   └── expense_provider.dart
├── screens/
│   └── home_screen.dart
├── utils/
│   ├── constants.dart
│   └── formatters.dart
├── widgets/
│   ├── expense_item.dart
│   ├── pie_chart_widget.dart
│   └── search_filter_widget.dart
```
