import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/formatters.dart';

class DailyWageScreen extends StatefulWidget {
  const DailyWageScreen({super.key});
  @override
  State<DailyWageScreen> createState() => _State();
}

class _State extends State<DailyWageScreen> {
  final _api = ApiService();
  List<dynamic> _records = [];
  List<dynamic> _projects = [];
  double _total = 0;
  Map<String, int> _att = {'present': 0, 'half_day': 0, 'absent': 0};
  bool _loading = true;
  String _month = DateTime.now().toString().substring(0, 7);
  int? _projectId;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _amtCtrl = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  String _status = 'present';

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
      final data = await _api.getDailyWages(month: _month, projectId: _projectId);
      if (mounted) setState(() {
        _records = data['records'] ?? [];
        _total = (data['total'] ?? 0).toDouble();
        final a = data['attendance'] ?? {};
        _att = {'present': a['present'] ?? 0, 'half_day': a['half_day'] ?? 0, 'absent': a['absent'] ?? 0};
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) { _msg('Enter worker name', Colors.orange); return; }
    try {
      await _api.createDailyWage({
        'wage_date': _date.toIso8601String().substring(0, 10),
        'worker_name': name,
        'work_type': _typeCtrl.text.trim().isNotEmpty ? _typeCtrl.text.trim() : null,
        'amount': _status == 'absent' ? 0 : (double.tryParse(_amtCtrl.text) ?? 0),
        'attendance_status': _status,
        if (_projectId != null) 'project_id': _projectId,
      });
      _nameCtrl.clear(); _typeCtrl.clear(); _amtCtrl.text = '0'; _status = 'present';
      final m = _date.toIso8601String().substring(0, 7);
      if (m != _month) _month = m;
      _load();
      _msg('Wage saved!', Colors.green);
    } catch (e) { _msg('Failed: $e', Colors.red); }
  }

  void _msg(String t, Color c) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), backgroundColor: c, duration: const Duration(seconds: 2))); }

  void _edit(Map<String, dynamic> r) {
    final ac = TextEditingController(text: '${r['amount'] ?? 0}');
    String es = r['attendance_status'] ?? 'present';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return AlertDialog(
        title: Text(r['worker_name'] ?? 'Edit', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          // Status buttons
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            ...[['Present', 'present', Colors.green], ['Half', 'half_day', Colors.orange], ['Absent', 'absent', Colors.red]].map((s) =>
              Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: GestureDetector(
                onTap: () => ss(() { es = s[1] as String; if (es == 'absent') ac.text = '0'; }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: es == s[1] ? (s[2] as Color) : (s[2] as Color).withOpacity(isDark ? 0.15 : 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: (s[2] as Color).withOpacity(0.5)),
                  ),
                  child: Text(s[0] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: es == s[1] ? Colors.white : s[2] as Color)),
                ),
              )),
            ),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: ac, keyboardType: TextInputType.number, readOnly: es == 'absent',
            decoration: const InputDecoration(labelText: 'Amount (Rs.)', prefixText: 'Rs. ', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            Navigator.pop(ctx);
            try {
              await _api.updateDailyWage(r['id'], {'wage_date': r['wage_date'], 'attendance_status': es, 'amount': es == 'absent' ? 0 : (double.tryParse(ac.text) ?? 0)});
              _load();
              _msg('Updated!', Colors.green);
            } catch (e) { _msg('Failed: $e', Colors.red); }
          }, child: const Text('Save')),
        ],
      );
    }));
  }

  Color _sc(String? s) => s == 'present' ? Colors.green : s == 'half_day' ? Colors.orange : Colors.red;
  String _sl(String? s) => s == 'present' ? 'P' : s == 'half_day' ? 'H' : 'A';
  String _sLabel(String? s) => s == 'present' ? 'Present' : s == 'half_day' ? 'Half Day' : 'Absent';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0d1230) : const Color(0xFFF0F4F8);
    final cardBg = isDark ? const Color(0xFF1a1f3a) : Colors.white;
    final border = isDark ? const Color(0xFF252a45) : const Color(0xFFE8ECF0);
    final muted = isDark ? Colors.white38 : Colors.grey.shade500;
    final textColor = isDark ? Colors.white : const Color(0xFF2C3E50);
    final green = isDark ? const Color(0xFF34d399) : const Color(0xFF27AE60);
    final blue = isDark ? const Color(0xFF60a5fa) : const Color(0xFF3498DB);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Daily Wages', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_month, size: 22), onPressed: () async {
            final p = await showDatePicker(context: context, initialDate: DateTime.parse('$_month-01'), firstDate: DateTime(2024), lastDate: DateTime(2030));
            if (p != null) { setState(() => _month = p.toString().substring(0, 7)); _load(); }
          }),
        ],
      ),
      body: Column(children: [
        // ── MONTH + ATTENDANCE SUMMARY ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: cardBg,
          child: Row(children: [
            Icon(Icons.calendar_today, size: 16, color: muted),
            const SizedBox(width: 8),
            Text(Formatters.monthYear(_month), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
            const Spacer(),
            _badge('${_att['present']}P', Colors.green, isDark),
            const SizedBox(width: 4),
            _badge('${_att['half_day']}H', Colors.orange, isDark),
            const SizedBox(width: 4),
            _badge('${_att['absent']}A', Colors.red, isDark),
            const SizedBox(width: 8),
            Text('Rs. ${Formatters.number(_total)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: green)),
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
              hintText: 'All Projects', hintStyle: TextStyle(fontSize: 13, color: muted),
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
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0f1a15) : const Color(0xFFF0FDF4),
            border: Border(bottom: BorderSide(color: green, width: 2)),
          ),
          child: Column(children: [
            // Row 1: Date + Worker + Type
            Row(children: [
              GestureDetector(
                onTap: () async { final p = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2024), lastDate: DateTime(2030)); if (p != null) setState(() => _date = p); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: cardBg, border: Border.all(color: border), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    Icon(Icons.today, size: 14, color: blue),
                    const SizedBox(width: 4),
                    Text('${_date.day}/${_date.month}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
                  ]),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(flex: 3, child: TextField(controller: _nameCtrl, style: TextStyle(fontSize: 13, color: textColor), decoration: InputDecoration(hintText: 'Worker name', hintStyle: TextStyle(fontSize: 12, color: muted), isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), filled: true, fillColor: cardBg))),
              const SizedBox(width: 6),
              Expanded(flex: 2, child: TextField(controller: _typeCtrl, style: TextStyle(fontSize: 13, color: textColor), decoration: InputDecoration(hintText: 'Type', hintStyle: TextStyle(fontSize: 12, color: muted), isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), filled: true, fillColor: cardBg))),
            ]),
            const SizedBox(height: 6),
            // Row 2: Amount + P/H/A + Save
            Row(children: [
              SizedBox(width: 80, child: TextField(controller: _amtCtrl, keyboardType: TextInputType.number, readOnly: _status == 'absent', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor), decoration: InputDecoration(hintText: 'Rs.', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), filled: true, fillColor: cardBg))),
              const SizedBox(width: 6),
              ...[['P', 'present', Colors.green], ['H', 'half_day', Colors.orange], ['A', 'absent', Colors.red]].map((s) =>
                Padding(padding: const EdgeInsets.only(right: 4), child: GestureDetector(
                  onTap: () => setState(() { _status = s[1] as String; if (_status == 'absent') _amtCtrl.text = '0'; }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _status == s[1] ? (s[2] as Color) : (s[2] as Color).withOpacity(isDark ? 0.15 : 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: (s[2] as Color).withOpacity(0.5)),
                    ),
                    child: Text(s[0] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _status == s[1] ? Colors.white : s[2] as Color)),
                  ),
                )),
              ),
              const Spacer(),
              SizedBox(height: 36, child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Save', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(backgroundColor: blue, padding: const EdgeInsets.symmetric(horizontal: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              )),
            ]),
          ]),
        ),

        // ── RECORDS ──
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.error_outline, size: 40, color: Colors.red.shade300),
                  const SizedBox(height: 8),
                  Text('Failed to load', style: TextStyle(color: muted)),
                  TextButton(onPressed: _load, child: const Text('Retry')),
                ]))
              : _records.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.people_outline, size: 48, color: muted.withOpacity(0.3)),
                    const SizedBox(height: 10),
                    Text('No wages in ${Formatters.monthYear(_month)}', style: TextStyle(color: muted, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('Add worker wages above', style: TextStyle(color: muted.withOpacity(0.6), fontSize: 12)),
                  ]))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      itemCount: _records.length,
                      itemBuilder: (context, i) {
                        final r = _records[i];
                        final st = r['attendance_status'] ?? 'present';
                        final proj = r['project'] != null ? r['project']['name'] : null;
                        return Dismissible(
                          key: Key('wg-${r['id']}'),
                          direction: DismissDirection.endToStart,
                          background: Container(color: Colors.red.shade400, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete_outline, color: Colors.white, size: 24)),
                          confirmDismiss: (_) => showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Delete?'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete', style: TextStyle(color: Colors.red)))])),
                          onDismissed: (_) { _api.deleteDailyWage(r['id']); _load(); },
                          child: InkWell(
                            onTap: () => _edit(r),
                            child: Container(
                              decoration: BoxDecoration(color: cardBg, border: Border(bottom: BorderSide(color: border))),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              child: Row(children: [
                                // Status badge
                                Container(
                                  width: 36, height: 36,
                                  decoration: BoxDecoration(color: _sc(st).withOpacity(isDark ? 0.15 : 0.08), borderRadius: BorderRadius.circular(8)),
                                  alignment: Alignment.center,
                                  child: Text(_sl(st), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _sc(st))),
                                ),
                                const SizedBox(width: 12),
                                // Info
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(r['worker_name'] ?? '-', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
                                  const SizedBox(height: 2),
                                  Row(children: [
                                    Text(Formatters.dayMonth(r['wage_date']), style: TextStyle(fontSize: 10, color: muted)),
                                    if (r['work_type'] != null) Text(' • ${r['work_type']}', style: TextStyle(fontSize: 10, color: muted)),
                                    if (proj != null) Text(' • $proj', style: TextStyle(fontSize: 10, color: muted.withOpacity(0.6))),
                                  ]),
                                ])),
                                // Amount
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                  Text('Rs. ${Formatters.number(r['amount'])}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: (r['amount'] ?? 0) > 0 ? green : muted)),
                                  Text(_sLabel(st), style: TextStyle(fontSize: 9, color: _sc(st), fontWeight: FontWeight.w600)),
                                ]),
                              ]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
        ),
      ]),
    );
  }

  Widget _badge(String label, Color color, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: color.withOpacity(isDark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
  );

  @override
  void dispose() { _nameCtrl.dispose(); _typeCtrl.dispose(); _amtCtrl.dispose(); super.dispose(); }
}
