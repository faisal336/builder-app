import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/formatters.dart';

class DailyExpenseScreen extends StatefulWidget {
  const DailyExpenseScreen({super.key});
  @override
  State<DailyExpenseScreen> createState() => _State();
}

class _State extends State<DailyExpenseScreen> {
  final _api = ApiService();
  List<dynamic> _records = [];
  List<dynamic> _projects = [];
  double _total = 0;
  bool _loading = true;
  String _month = DateTime.now().toString().substring(0, 7);
  int? _projectId;
  String? _error;

  final _itemCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    try {
      final data = await _api.getProjects();
      if (mounted) setState(() => _projects = data['data'] ?? []);
    } catch (_) {}
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _api.getDailyExpenses(month: _month, projectId: _projectId);
      if (mounted) setState(() { _records = data['records'] ?? []; _total = (data['total'] ?? 0).toDouble(); _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  Future<void> _save() async {
    final item = _itemCtrl.text.trim();
    final cost = double.tryParse(_costCtrl.text.trim()) ?? 0;
    if (item.isEmpty) { _showMsg('Enter item name', Colors.orange); return; }
    if (cost <= 0) { _showMsg('Enter valid cost', Colors.orange); return; }

    try {
      await _api.createDailyExpense({
        'record_date': _date.toIso8601String().substring(0, 10),
        'item': item,
        'cost': cost,
        if (_projectId != null) 'project_id': _projectId,
      });
      _itemCtrl.clear();
      _costCtrl.clear();
      // Switch month to match saved date
      final m = _date.toIso8601String().substring(0, 7);
      if (m != _month) _month = m;
      _load();
      _showMsg('Expense saved!', Colors.green);
    } catch (e) { _showMsg('Failed: $e', Colors.red); }
  }

  void _showMsg(String msg, Color c) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: c, duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0d1230) : const Color(0xFFF0F4F8);
    final cardBg = isDark ? const Color(0xFF1a1f3a) : Colors.white;
    final border = isDark ? const Color(0xFF252a45) : const Color(0xFFE8ECF0);
    final muted = isDark ? Colors.white38 : Colors.grey.shade500;
    final textColor = isDark ? Colors.white : const Color(0xFF2C3E50);
    final green = isDark ? const Color(0xFF34d399) : const Color(0xFF27AE60);
    final red = isDark ? const Color(0xFFf87171) : const Color(0xFFE74C3C);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Daily Expenses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_month, size: 22), onPressed: () async {
            final p = await showDatePicker(context: context, initialDate: DateTime.parse('$_month-01'), firstDate: DateTime(2024), lastDate: DateTime(2030));
            if (p != null) { setState(() => _month = p.toString().substring(0, 7)); _load(); }
          }),
        ],
      ),
      body: Column(children: [
        // ── MONTH + TOTAL ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: cardBg,
          child: Row(children: [
            Icon(Icons.calendar_today, size: 16, color: muted),
            const SizedBox(width: 8),
            Text(Formatters.monthYear(_month), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
            const Spacer(),
            Text('Rs. ${Formatters.number(_total)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: green)),
          ]),
        ),
        Divider(height: 1, color: border),

        // ── PROJECT FILTER ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: isDark ? const Color(0xFF101530) : const Color(0xFFF8FAFC),
          child: DropdownButtonFormField<int?>(
            value: _projectId, isDense: true, isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              prefixIcon: Icon(Icons.business, size: 18, color: muted),
              hintText: 'All Projects',
              hintStyle: TextStyle(fontSize: 13, color: muted),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border)),
              filled: true, fillColor: cardBg,
            ),
            style: TextStyle(fontSize: 13, color: textColor),
            items: [
              DropdownMenuItem<int?>(value: null, child: Text('All Projects', style: TextStyle(fontSize: 13, color: muted))),
              ..._projects.map((p) => DropdownMenuItem<int?>(value: p['id'] as int, child: Text(p['name'] ?? '', style: const TextStyle(fontSize: 13)))),
            ],
            onChanged: (v) { setState(() => _projectId = v); _load(); },
          ),
        ),
        Divider(height: 1, color: border),

        // ── ADD FORM ──
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0f1a15) : const Color(0xFFF0FDF4),
            border: Border(bottom: BorderSide(color: green, width: 2)),
          ),
          child: Column(children: [
            Row(children: [
              // Date
              GestureDetector(
                onTap: () async {
                  final p = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2024), lastDate: DateTime(2030));
                  if (p != null) setState(() => _date = p);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: cardBg, border: Border.all(color: border), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    Icon(Icons.today, size: 14, color: green),
                    const SizedBox(width: 4),
                    Text('${_date.day} ${_monthName(_date.month)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
                  ]),
                ),
              ),
              const Spacer(),
              Text('Add New Expense', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: green)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _itemCtrl,
                  style: TextStyle(fontSize: 14, color: textColor),
                  decoration: InputDecoration(
                    hintText: 'What did you buy?',
                    hintStyle: TextStyle(fontSize: 13, color: muted),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true, fillColor: cardBg,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 90,
                child: TextField(
                  controller: _costCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Rs.',
                    hintStyle: TextStyle(fontSize: 13, color: muted),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true, fillColor: cardBg,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40, width: 40,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: green, padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: const Icon(Icons.add, size: 22, color: Colors.white),
                ),
              ),
            ]),
          ]),
        ),

        // ── RECORDS LIST ──
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.error_outline, size: 40, color: red),
                  const SizedBox(height: 8),
                  Text('Failed to load', style: TextStyle(color: muted, fontSize: 14)),
                  TextButton(onPressed: _load, child: const Text('Retry')),
                ]))
              : _records.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.receipt_long, size: 48, color: muted.withOpacity(0.3)),
                    const SizedBox(height: 10),
                    Text('No expenses in ${Formatters.monthYear(_month)}', style: TextStyle(color: muted, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('Add your first expense above', style: TextStyle(color: muted.withOpacity(0.6), fontSize: 12)),
                  ]))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      itemCount: _records.length,
                      itemBuilder: (context, i) {
                        final r = _records[i];
                        final projName = r['project'] != null ? r['project']['name'] : null;
                        return Dismissible(
                          key: Key('exp-${r['id']}'),
                          direction: DismissDirection.endToStart,
                          background: Container(color: Colors.red.shade400, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete_outline, color: Colors.white, size: 24)),
                          confirmDismiss: (_) => showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Delete this expense?'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c, true), child: Text('Delete', style: TextStyle(color: red)))])),
                          onDismissed: (_) { _api.deleteDailyExpense(r['id']); _load(); },
                          child: Container(
                            decoration: BoxDecoration(color: cardBg, border: Border(bottom: BorderSide(color: border))),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Row(children: [
                              // Date
                              SizedBox(width: 42, child: Column(children: [
                                Text(Formatters.dayMonth(r['record_date']).split(' ')[0], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
                                Text(Formatters.dayMonth(r['record_date']).split(' ').length > 1 ? Formatters.dayMonth(r['record_date']).split(' ')[1] : '', style: TextStyle(fontSize: 9, color: muted)),
                              ])),
                              const SizedBox(width: 12),
                              // Info
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(r['item'] ?? '-', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
                                if (projName != null) Text(projName, style: TextStyle(fontSize: 11, color: muted)),
                              ])),
                              // Amount
                              Text('Rs. ${Formatters.number(r['cost'])}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: red)),
                            ]),
                          ),
                        );
                      },
                    ),
                  ),
        ),
      ]),
    );
  }

  String _monthName(int m) => ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];

  @override
  void dispose() { _itemCtrl.dispose(); _costCtrl.dispose(); super.dispose(); }
}
