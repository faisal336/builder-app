import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class QuotationListScreen extends StatefulWidget {
  const QuotationListScreen({super.key});

  @override
  State<QuotationListScreen> createState() => _QuotationListScreenState();
}

class _QuotationListScreenState extends State<QuotationListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _quotations = [];
  bool _isLoading = true;
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadQuotations();
  }

  Future<void> _loadQuotations({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }
    setState(() => refresh ? _isLoading = true : _isLoadingMore = true);
    try {
      final data = await _api.getQuotations(page: _page);
      final items = data['data'] ?? [];
      setState(() {
        if (refresh) {
          _quotations = items;
        } else {
          _quotations.addAll(items);
        }
        _hasMore = items.isNotEmpty && (data['next_page_url'] != null);
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _loadMore() {
    if (!_isLoadingMore && _hasMore) {
      _page++;
      _loadQuotations();
    }
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
      case 'accepted':
        return AppTheme.accentColor;
      case 'rejected':
      case 'declined':
        return AppTheme.dangerColor;
      case 'sent':
        return AppTheme.secondaryColor;
      case 'expired':
        return Colors.grey;
      default:
        return AppTheme.warningColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'کوٹیشنز' : 'Quotations'),
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _quotations.isEmpty
                    ? Center(
                        child: Text(locale.isUrdu
                            ? 'کوئی کوٹیشن نہیں'
                            : 'No quotations found'),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadQuotations(refresh: true),
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (scroll) {
                            if (scroll.metrics.pixels >=
                                scroll.metrics.maxScrollExtent - 200) {
                              _loadMore();
                            }
                            return false;
                          },
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount:
                                _quotations.length + (_hasMore ? 1 : 0),
                            itemBuilder: (_, i) {
                              if (i >= _quotations.length) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                );
                              }
                              return _buildQuotationCard(
                                  _quotations[i], locale);
                            },
                          ),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/quotations/form');
          _loadQuotations(refresh: true);
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildQuotationCard(
      Map<String, dynamic> quotation, LocaleService locale) {
    final status = quotation['status'] ?? 'draft';
    final color = _statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await Navigator.pushNamed(
            context,
            '/quotations/detail',
            arguments: quotation,
          );
          _loadQuotations(refresh: true);
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      quotation['client']?['name'] ??
                          quotation['client_name'] ??
                          '-',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.toString().toUpperCase(),
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.business, size: 13, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      quotation['project']?['name'] ??
                          quotation['project_name'] ??
                          '-',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Formatters.date(quotation['date'] ?? quotation['created_at']),
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                  Text(
                    Formatters.currency(quotation['total'] ??
                        quotation['grand_total'] ??
                        quotation['total_amount']),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
