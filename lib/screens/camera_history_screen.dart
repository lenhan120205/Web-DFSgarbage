import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class CameraHistoryScreen extends StatefulWidget {
  final String binId;

  const CameraHistoryScreen({super.key, required this.binId});

  @override
  State<CameraHistoryScreen> createState() => _CameraHistoryScreenState();
}

class _CameraHistoryScreenState extends State<CameraHistoryScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  bool _isLoading = false;
  late Query _historyQuery;

  @override
  void initState() {
    super.initState();
    final cutoff = DateTime.now()
        .subtract(const Duration(hours: 24))
        .millisecondsSinceEpoch;
        
    _historyQuery = _dbRef
        .child('camera_history/${widget.binId}')
        .orderByChild('timestamp')
        .startAt(cutoff);
  }

  String _formatTimestamp(int ms) {
    final date = DateTime.fromMillisecondsSinceEpoch(ms);
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$hour:$minute - $day/$month';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text('Lịch sử Camera (${widget.binId})'),
        backgroundColor: cs.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<DatabaseEvent>(
              stream: _historyQuery.onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Lỗi tải dữ liệu',
                      style: TextStyle(color: cs.error),
                    ),
                  );
                }

                final data = snapshot.data?.snapshot.value;
                if (data == null || data is! Map) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history,
                            size: 64, color: cs.onSurface.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có ảnh nào trong 24h qua.',
                          style: TextStyle(
                            fontSize: 16,
                            color: cs.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Parse and sort data
                final List<Map<String, dynamic>> items = [];
                data.forEach((key, value) {
                  if (value is Map && value['isHidden'] != true) {
                    items.add({
                      'key': key.toString(),
                      'image': value['image'],
                      'timestamp': value['timestamp'] ?? 0,
                    });
                  }
                });

                // Sort newest first
                items.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 4 / 3.5, // Tùy chỉnh tỷ lệ (ảnh + text)
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final timestamp = item['timestamp'] as int;
                    final base64String = item['image'] as String;

                    return Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outline.withOpacity(0.3)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Builder(builder: (context) {
                              if (base64String.isEmpty) {
                                return Container(
                                  color: Colors.black12,
                                  child: const Center(
                                    child: Icon(Icons.image_not_supported),
                                  ),
                                );
                              }

                              try {
                                String cleanBase64 = base64String;
                                if (cleanBase64.contains(',')) {
                                  cleanBase64 = cleanBase64.split(',').last;
                                }
                                cleanBase64 = cleanBase64.replaceAll(RegExp(r'\s+'), '');
                                int padding = cleanBase64.length % 4;
                                if (padding > 0) {
                                  cleanBase64 += '=' * (4 - padding);
                                }

                                return Image.memory(
                                  base64Decode(cleanBase64),
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      size: 40,
                                      color: cs.error,
                                    ),
                                  ),
                                );
                              } catch (e) {
                                return Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    size: 40,
                                    color: cs.error,
                                  ),
                                );
                              }
                            }),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surface,
                              border: Border(
                                top: BorderSide(
                                    color: cs.outline.withOpacity(0.3)),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 14,
                                      color: cs.onSurface.withOpacity(0.6),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _formatTimestamp(timestamp),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurface.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  onPressed: () async {
                                    // Đánh dấu ẩn ảnh trên Realtime Database
                                    final itemKey = item['key'] as String;
                                    await _dbRef
                                        .child('camera_history/${widget.binId}/$itemKey')
                                        .update({'isHidden': true});
                                  },
                                  icon: Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: cs.error,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
