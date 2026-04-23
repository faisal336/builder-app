import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../widgets/connectivity_banner.dart';

class ClientListScreen extends StatefulWidget {
  const ClientListScreen({super.key});

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _clients = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getClients(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );
      setState(() {
        _clients = data['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'کلائنٹس' : 'Clients'),
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: locale.isUrdu ? 'نام یا فون سے تلاش کریں...' : 'Search by name or phone...',
                hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          _loadClients();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                isDense: true,
              ),
              onSubmitted: (value) {
                setState(() => _searchQuery = value.trim());
                _loadClients();
              },
            ),
          ),
          // Client list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _clients.isEmpty
                    ? Center(
                        child: Text(
                          locale.isUrdu ? 'کوئی کلائنٹ نہیں ملا' : 'No clients found',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadClients,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _clients.length,
                          itemBuilder: (_, i) => _buildClientCard(_clients[i], locale),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/clients/form');
          _loadClients();
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildClientCard(Map<String, dynamic> client, LocaleService locale) {
    final name = locale.tr(client['name'], client['name_ur']);
    final phone = client['phone'] ?? '-';
    final activeProjects = client['active_projects_count'] ?? client['projects_count'] ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () async {
          await Navigator.pushNamed(context, '/clients/detail', arguments: client);
          _loadClients();
        },
        leading: CircleAvatar(
          backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
          child: Text(
            (name.isNotEmpty ? name[0] : '?').toUpperCase(),
            style: const TextStyle(
              color: AppTheme.secondaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Row(
          children: [
            Icon(Icons.phone, size: 12, color: Colors.grey.shade500),
            const SizedBox(width: 4),
            Text(phone, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            const SizedBox(width: 12),
            Icon(Icons.work_outline, size: 12, color: Colors.grey.shade500),
            const SizedBox(width: 4),
            Text(
              '$activeProjects ${locale.isUrdu ? "پروجیکٹس" : "projects"}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
