import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _projects = [];
  bool _isLoading = true;
  String? _statusFilter;

  final List<Map<String, String>> _statusOptions = [
    {'value': '', 'en': 'All', 'ur': 'سب'},
    {'value': 'in_progress', 'en': 'Active', 'ur': 'فعال'},
    {'value': 'completed', 'en': 'Completed', 'ur': 'مکمل'},
    {'value': 'on_hold', 'en': 'On Hold', 'ur': 'معطل'},
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getProjects(
        status: _statusFilter != null && _statusFilter!.isNotEmpty ? _statusFilter : null,
      );
      setState(() {
        _projects = data['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'in_progress':
        return AppTheme.accentColor;
      case 'completed':
        return AppTheme.secondaryColor;
      case 'on_hold':
        return AppTheme.warningColor;
      case 'pending':
        return Colors.grey;
      case 'cancelled':
        return AppTheme.dangerColor;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'پروجیکٹس' : 'Projects'),
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          // Status filter chips
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _statusOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final option = _statusOptions[i];
                  final isSelected = (_statusFilter ?? '') == option['value'];
                  return FilterChip(
                    selected: isSelected,
                    label: Text(
                      locale.isUrdu ? option['ur']! : option['en']!,
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected ? Colors.white : AppTheme.primaryColor,
                      ),
                    ),
                    selectedColor: AppTheme.primaryColor,
                    backgroundColor: Colors.grey.shade100,
                    checkmarkColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onSelected: (_) {
                      setState(() => _statusFilter = option['value']);
                      _loadProjects();
                    },
                  );
                },
              ),
            ),
          ),
          // Project list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _projects.isEmpty
                    ? Center(
                        child: Text(
                          locale.isUrdu ? 'کوئی پروجیکٹ نہیں ملا' : 'No projects found',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadProjects,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _projects.length,
                          itemBuilder: (_, i) => _buildProjectCard(_projects[i], locale),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/projects/form');
          _loadProjects();
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project, LocaleService locale) {
    final name = locale.tr(project['name'], project['name_ur']);
    final clientName = project['client']?['name'] ?? '-';
    final status = project['status'] ?? 'pending';
    final budget = project['budget'];
    final statusColor = _statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () async {
          await Navigator.pushNamed(context, '/projects/detail', arguments: project);
          _loadProjects();
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.1),
          child: Icon(Icons.work, size: 20, color: statusColor),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.person_outline, size: 12, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    clientName,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              Formatters.currency(budget),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status.replaceAll('_', ' '),
            style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
