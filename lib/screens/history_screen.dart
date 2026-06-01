import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/audio_service.dart';

// FIX: All fields made mutable (non-final) so they can be updated during grouping
class HistoryItem {
  final String sessionId;
  final String date;
  String provider;   // mutable
  String bet;        // mutable
  String win;        // mutable
  String credit;     // mutable
  String debit;      // mutable

  HistoryItem({
    required this.sessionId,
    required this.date,
    required this.provider,
    required this.bet,
    required this.win,
    required this.credit,
    required this.debit,
  });
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryItem> data = [];
  List<HistoryItem> filteredData = [];
  bool loading = false;
  bool refreshing = false;
  int page = 1;
  final int perPage = 10;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  List<HistoryItem> _normalizeAndGroup(List<dynamic> rows) {
    final map = <String, HistoryItem>{};
    const scale = 100;

    for (var item in rows) {
      final sessionId = item['sessionId'] ??
          item['meta']?['roundId'] ??
          item['meta']?['rawPayload']?['historyId'] ??
          'unknown';

      if (!map.containsKey(sessionId)) {
        map[sessionId] = HistoryItem(
          sessionId: sessionId,
          date: item['createdAt'] ?? '',
          provider: item['meta']?['provider'] ?? 'UNKNOWN',
          bet: '0.00',
          win: '0.00',
          credit: '0.00',
          debit: '0.00',
        );
      }

      final current = map[sessionId]!;
      current.provider = item['meta']?['provider'] ?? current.provider;

      // BGaming format
      if (item['action'] == 'bet') {
        final currentBet = double.tryParse(current.bet) ?? 0;
        // FIX: correct null-safe num→double conversion
        final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
        current.bet = (currentBet + amount).toStringAsFixed(2);
      }

      if (item['action'] == 'win') {
        final currentWin = double.tryParse(current.win) ?? 0;
        // FIX: was `?.()` which is invalid syntax — corrected to `.toDouble()`
        final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
        current.win = (currentWin + amount).toStringAsFixed(2);
      }

      // JDB format
      if (item['meta']?['rawPayload'] != null) {
        final payload = item['meta']['rawPayload'];
        final currentBet = double.tryParse(current.bet) ?? 0;
        final currentWin = double.tryParse(current.win) ?? 0;
        current.bet = (currentBet +
                ((payload['bet'] as num?)?.abs().toDouble() ?? 0) * scale)
            .toStringAsFixed(2);
        current.win = (currentWin +
                ((payload['win'] as num?)?.toDouble() ?? 0) * scale)
            .toStringAsFixed(2);
      }
    }

    return map.values.map((item) {
      final bet = double.tryParse(item.bet) ?? 0;
      final win = double.tryParse(item.win) ?? 0;
      final profit = win - bet;

      return HistoryItem(
        sessionId: item.sessionId,
        date: item.date,
        provider: item.provider,
        bet: (bet / scale).toStringAsFixed(2),
        win: (win / scale).toStringAsFixed(2),
        credit: profit > 0 ? (profit / scale).toStringAsFixed(2) : '0.00',
        debit: profit < 0 ? (profit.abs() / scale).toStringAsFixed(2) : '0.00',
      );
    }).toList();
  }

  Future<void> _fetchData({bool showLoading = true}) async {
    try {
      if (showLoading) {
        setState(() {
          loading = true;
        });
      }

      final response = await ApiService.get('/auth/bethistory');
      final processed = _normalizeAndGroup(response.data['transactions'] ?? []);

      setState(() {
        data = processed;
        filteredData = processed;
        page = 1;
      });
    } catch (e) {
      debugPrint('Error fetching history: $e');
      setState(() {
        data = [];
        filteredData = [];
      });
    } finally {
      setState(() {
        loading = false;
        refreshing = false;
      });
    }
  }

  List<HistoryItem> _getPaginatedData() {
    final start = (page - 1) * perPage;
    final end = page * perPage;
    return filteredData.sublist(start, end.clamp(0, filteredData.length));
  }

  int get totalPages => (filteredData.length / perPage).ceil();

  @override
  Widget build(BuildContext context) {
    final audioService = Provider.of<AudioService>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFF0a0a0a),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFffd700)),
          onPressed: () {
            audioService.playClickSound();
            context.pop();
          },
        ),
        title: const Text(
          'Account Statement',
          style: TextStyle(
            color: Color(0xFFffd700),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: Color(0xFF333333), height: 1),
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFffd700)),
            )
          : Column(
              children: [
                // Header row
                Container(
                  color: const Color(0xFF1a1a1a),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 28,
                        child: Text(
                          'Date',
                          style: TextStyle(
                            color: Color(0xFFffd700),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 18,
                        child: Text(
                          'Provider',
                          style: TextStyle(
                            color: Color(0xFFffd700),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 13,
                        child: Text(
                          'Bet (₹)',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Color(0xFFffd700),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 13,
                        child: Text(
                          'Win (₹)',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Color(0xFFffd700),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 13,
                        child: Text(
                          'Credit (₹)',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Color(0xFFffd700),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 13,
                        child: Text(
                          'Debit (₹)',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Color(0xFFffd700),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Data rows
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                        refreshing = true;
                      });
                      await _fetchData(showLoading: false);
                    },
                    color: const Color(0xFFffd700),
                    child: filteredData.isEmpty
                        ? const Center(
                            child: Text(
                              'No Data Found',
                              style: TextStyle(color: Color(0xFF666666), fontSize: 16),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _getPaginatedData().length,
                            itemBuilder: (context, index) {
                              final item = _getPaginatedData()[index];
                              return Container(
                                color: const Color(0xFF0f0f0f),
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: Color(0xFF222222), width: 1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 28,
                                      child: Text(
                                        DateTime.tryParse(item.date)?.toLocal().toString() ?? item.date,
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 18,
                                      child: Text(
                                        item.provider,
                                        style: const TextStyle(
                                          color: Color(0xFFffd700),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 13,
                                      child: Text(
                                        '₹${item.bet}',
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 13,
                                      child: Text(
                                        '₹${item.win}',
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 13,
                                      child: Text(
                                        (double.tryParse(item.credit) ?? 0) > 0
                                            ? '₹${item.credit}'
                                            : '--',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          color: (double.tryParse(item.credit) ?? 0) > 0
                                              ? const Color(0xFF00ff00)
                                              : Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 13,
                                      child: Text(
                                        (double.tryParse(item.debit) ?? 0) > 0
                                            ? '₹${item.debit}'
                                            : '--',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          color: (double.tryParse(item.debit) ?? 0) > 0
                                              ? const Color(0xFFff4444)
                                              : Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
                // Pagination
                if (filteredData.isNotEmpty)
                  Container(
                    color: const Color(0xFF111111),
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: Color(0xFF333333), width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: page > 1
                              ? () {
                                  audioService.playClickSound();
                                  setState(() {
                                    page--;
                                  });
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                page > 1 ? const Color(0xFFffd700) : const Color(0xFF444444),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          ),
                          child: const Text(
                            'Prev',
                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Page $page of $totalPages',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: page < totalPages
                              ? () {
                                  audioService.playClickSound();
                                  setState(() {
                                    page++;
                                  });
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: page < totalPages
                                ? const Color(0xFFffd700)
                                : const Color(0xFF444444),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          ),
                          child: const Text(
                            'Next',
                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}