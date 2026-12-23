import 'package:flutter/material.dart';
import 'package:salesiq_mobilisten/salesiq_mobilisten.dart';

import '../state/app_scope.dart';
import '../theme/theme.dart';
import '../widgets/ui/ui.dart';

/// Detail E — department picker. `getDepartments` feeds a tap-to-select list,
/// under a "No department" row that clears the choice. Selecting a row records
/// the choice in `AppState.department` and pops; the current choice shows a
/// check mark. Mirrors the v3 mockup "Department" picker.
class DepartmentPickerScreen extends StatefulWidget {
  const DepartmentPickerScreen({super.key});

  @override
  State<DepartmentPickerScreen> createState() => _DepartmentPickerScreenState();
}

class _DepartmentPickerScreenState extends State<DepartmentPickerScreen> {
  List<SalesIQDepartment> _departments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Fetch the chat departments configured in the SalesIQ portal.
      final departments = await ZohoSalesIQ.conversation.getDepartments();
      if (!mounted) return;
      setState(() {
        _departments = departments;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _select(String? name) {
    // Record the choice. The Zylker store passes it as the `departmentName`
    // argument of ZohoSalesIQ.chat.start(...); with none, SalesIQ routes the
    // chat by itself.
    AppScope.of(context).department.value = name;
    showToast(name == null ? 'No department set' : 'Department set to $name',
        ToastTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final selected = AppScope.of(context).department.value;
    final check = Icon(AppIcons.of(AppIcon.check),
        size: 18, color: context.colors.primary);
    return ScreenScaffold(
      title: 'Department',
      subtitle: 'Route new chats to…',
      children: [
        AppCard(
          children: stateRows(
            loading: _loading,
            error: _error,
            empty: _departments.isEmpty,
            onRetry: _load,
            skeletonRows: 4,
            emptyIcon: AppIcon.department,
            emptyTitle: 'No departments',
            emptySubtitle: 'Sign in with real keys to list departments',
            children: [
              ListRow(
                title: 'No department',
                subtitle: 'SalesIQ routes the chat',
                icon: AppIcon.close,
                tint: IconTint.accent,
                trailing: selected == null ? check : null,
                onTap: () => _select(null),
              ),
              ..._departments.map((department) {
                final isSelected =
                    selected != null && department.name == selected;
                final available = department.available ?? false;
                return ListRow(
                  title: department.name ?? 'Unknown',
                  subtitle: available ? 'Online' : 'Offline',
                  icon: AppIcon.department,
                  tint: available ? IconTint.secondary : IconTint.primary,
                  trailing: isSelected ? check : null,
                  onTap: () => _select(department.name),
                );
              }),
            ],
          ),
        ),
        const Section(
          footer:
              'getDepartments feeds the picker — tapping records the selection, '
              'no drill-in. The Zylker store routes its chats via '
              'chat.start(departmentName); with no department, SalesIQ routes '
              'the chat by itself.',
          child: SizedBox.shrink(),
        ),
      ],
    );
  }
}
