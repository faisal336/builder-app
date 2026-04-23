import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class SupplierListScreen extends StatefulWidget {
  const SupplierListScreen({super.key});

  @override
  State<SupplierListScreen> createState() => _SupplierListScreenState();
}

class _SupplierListScreenState extends State<SupplierListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _suppliers = [];
  List<dynamic> _filtered = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getSuppliers(page: 1);
      setState(() {
        _suppliers = data['data'] ?? [];
        _applySearch();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _applySearch() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _filtered = List.from(_suppliers);
    } else {
      _filtered = _suppliers.where((s) {
        final name = (s['name'] ?? '').toString().toLowerCase();
        final nameUr = (s['name_ur'] ?? '').toString().toLowerCase();
        final phone = (s['phone'] ?? '').toString().toLowerCase();
        final business = (s['business_name'] ?? '').toString().toLowerCase();
        return name.contains(query) ||
            nameUr.contains(query) ||
            phone.contains(query) ||
            business.contains(query);
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: locale.isUrdu ? 'نام، فون تلاش کریں...' : 'Search name, phone...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() => _applySearch()),
              )
            : Text(locale.isUrdu ? 'سپلائرز' : 'Suppliers'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  _applySearch();
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? Center(
                        child: Text(
                          locale.isUrdu ? 'کوئی سپلائر نہیں ملا' : 'No suppliers found',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadSuppliers,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _buildSupplierCard(_filtered[i], locale),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/suppliers/form');
          _loadSuppliers();
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSupplierCard(Map<String, dynamic> supplier, LocaleService locale) {
    final balance = _parseDouble(supplier['balance']);
    final balanceColor = balance > 0 ? AppTheme.dangerColor : balance < 0 ? AppTheme.accentColor : Colors.grey;
    final balanceLabel = balance > 0
        ? (locale.isUrdu ? 'واجب الادا' : 'We Owe')
        : balance < 0
            ? (locale.isUrdu ? 'وصولی' : 'They Owe')
            : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await Navigator.pushNamed(context, '/suppliers/detail', arguments: supplier);
          _loadSuppliers();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
                child: Text(
                  (supplier['name'] ?? 'S')[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.secondaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.tr(supplier['name'], supplier['name_ur']),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (supplier['phone'] != null) ...[
                          Icon(Icons.phone, size: 12, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            supplier['phone'],
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                        if (supplier['business_name'] != null && supplier['business_name'].toString().isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.business, size: 12, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              supplier['business_name'],
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.currency(balance.abs()),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: balanceColor,
                    ),
                  ),
                  if (balanceLabel.isNotEmpty)
                    Text(
                      balanceLabel,
                      style: TextStyle(fontSize: 10, color: balanceColor),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
