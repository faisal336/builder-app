import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class QuotationDetailScreen extends StatefulWidget {
  const QuotationDetailScreen({super.key});

  @override
  State<QuotationDetailScreen> createState() => _QuotationDetailScreenState();
}

class _QuotationDetailScreenState extends State<QuotationDetailScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _quotation;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _quotation == null) {
      _quotation = args;
      _loadDetail(args['id'] as int);
    }
  }

  Future<void> _loadDetail(int id) async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getQuotationDetail(id);
      setState(() {
        _quotation = data['data'] ?? data;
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
        title: Text(locale.isUrdu ? 'کوٹیشن تفصیلات' : 'Quotation Detail'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _quotation == null
              ? Center(
                  child: Text(locale.isUrdu
                      ? 'تفصیلات دستیاب نہیں'
                      : 'Details not available'),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      _loadDetail(_quotation!['id'] as int),
                  child: Column(
                    children: [
                      const ConnectivityBanner(),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            _buildHeaderCard(locale),
                            const SizedBox(height: 12),
                            _buildItemsTable(locale),
                            const SizedBox(height: 12),
                            _buildTotalsCard(locale),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard(LocaleService locale) {
    final q = _quotation!;
    final status = q['status'] ?? 'draft';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    locale.isUrdu ? 'کوٹیشن معلومات' : 'Quotation Info',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toString().toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            _infoRow(
              locale.isUrdu ? 'کلائنٹ' : 'Client',
              q['client']?['name'] ?? q['client_name'] ?? '-',
            ),
            _infoRow(
              locale.isUrdu ? 'پروجیکٹ' : 'Project',
              q['project']?['name'] ?? q['project_name'] ?? '-',
            ),
            _infoRow(
              locale.isUrdu ? 'تاریخ' : 'Date',
              Formatters.date(q['date'] ?? q['created_at']),
            ),
            if (q['valid_until'] != null)
              _infoRow(
                locale.isUrdu ? 'میعاد' : 'Valid Until',
                Formatters.date(q['valid_until']),
              ),
            _infoRow(
              locale.isUrdu ? 'کل رقم' : 'Total',
              Formatters.currency(
                  q['grand_total'] ?? q['total'] ?? q['total_amount']),
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? AppTheme.primaryColor : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsTable(LocaleService locale) {
    final items = (_quotation!['items'] as List<dynamic>?) ?? [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              locale.isUrdu ? 'آئٹمز' : 'Items',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    locale.isUrdu ? 'کوئی آئٹم نہیں' : 'No items',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 16,
                  headingRowHeight: 36,
                  dataRowMinHeight: 32,
                  dataRowMaxHeight: 44,
                  headingTextStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                  dataTextStyle: const TextStyle(fontSize: 12),
                  columns: [
                    DataColumn(
                        label:
                            Text(locale.isUrdu ? 'تفصیل' : 'Description')),
                    DataColumn(
                        label: Text(locale.isUrdu ? 'مقدار' : 'Qty'),
                        numeric: true),
                    DataColumn(
                        label: Text(locale.isUrdu ? 'اکائی' : 'Unit')),
                    DataColumn(
                        label: Text(locale.isUrdu ? 'ریٹ' : 'Rate'),
                        numeric: true),
                    DataColumn(
                        label: Text(locale.isUrdu ? 'رقم' : 'Amount'),
                        numeric: true),
                  ],
                  rows: items.map<DataRow>((item) {
                    final qty =
                        double.tryParse('${item['quantity']}') ?? 0;
                    final rate = double.tryParse('${item['rate']}') ??
                        double.tryParse('${item['unit_price']}') ??
                        0;
                    final amount =
                        double.tryParse('${item['amount']}') ??
                            double.tryParse('${item['total']}') ??
                            qty * rate;
                    return DataRow(cells: [
                      DataCell(SizedBox(
                        width: 120,
                        child: Text(item['description'] ?? '',
                            style: const TextStyle(fontSize: 12)),
                      )),
                      DataCell(Text(Formatters.number(qty))),
                      DataCell(Text(item['unit'] ?? '-',
                          style: const TextStyle(fontSize: 11))),
                      DataCell(Text(Formatters.currency(rate))),
                      DataCell(Text(
                        Formatters.currency(amount),
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      )),
                    ]);
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsCard(LocaleService locale) {
    final q = _quotation!;
    final subtotal = double.tryParse('${q['subtotal']}') ??
        double.tryParse('${q['total']}') ??
        0;
    final tax = double.tryParse('${q['tax']}') ??
        double.tryParse('${q['tax_amount']}') ??
        0;
    final grandTotal = double.tryParse('${q['grand_total']}') ??
        double.tryParse('${q['total_amount']}') ??
        subtotal + tax;

    return Card(
      color: AppTheme.primaryColor.withOpacity(0.03),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _totalRow(locale.isUrdu ? 'ذیلی کل' : 'Subtotal',
                Formatters.currency(subtotal)),
            if (tax > 0)
              _totalRow(
                  locale.isUrdu ? 'ٹیکس' : 'Tax', Formatters.currency(tax)),
            const Divider(),
            _totalRow(
              locale.isUrdu ? 'کل رقم' : 'Grand Total',
              Formatters.currency(grandTotal),
              isGrand: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool isGrand = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isGrand ? 14 : 13,
              fontWeight: isGrand ? FontWeight.w700 : FontWeight.w400,
              color: isGrand ? AppTheme.primaryColor : Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isGrand ? 16 : 13,
              fontWeight: isGrand ? FontWeight.w700 : FontWeight.w500,
              color: isGrand ? AppTheme.primaryColor : null,
            ),
          ),
        ],
      ),
    );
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
}
