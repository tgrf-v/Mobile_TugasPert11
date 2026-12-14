import 'package:flutter/material.dart';

/// Komponen bar pencarian teks, filter User ID, dan indikator jumlah data.
class PostFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String keyword;
  final int? selectedUserId;
  final int visibleCount;
  final int totalCount;
  final ValueChanged<String> onKeywordChanged;
  final ValueChanged<int?> onUserChanged;
  final VoidCallback onClearKeyword;

  const PostFilterBar({
    super.key,
    required this.controller,
    required this.keyword,
    required this.selectedUserId,
    required this.visibleCount,
    required this.totalCount,
    required this.onKeywordChanged,
    required this.onUserChanged,
    required this.onClearKeyword,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: controller,
            onChanged: onKeywordChanged,
            decoration: InputDecoration(
              labelText: 'Cari judul/isi',
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: keyword.isNotEmpty
                  ? IconButton(
                      onPressed: onClearKeyword,
                      tooltip: 'Hapus kata kunci',
                      icon: const Icon(Icons.close),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF1E40AF),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'User ID: ',
                style: TextStyle(fontSize: 13, color: Color(0xFF334155)),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int?>(
                    value: selectedUserId,
                    isDense: true,
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua'),
                      ),
                      for (var i = 1; i <= 10; i++)
                        DropdownMenuItem<int?>(value: i, child: Text('$i')),
                    ],
                    onChanged: onUserChanged,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$visibleCount / $totalCount data',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
