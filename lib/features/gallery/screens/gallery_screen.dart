import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../core/utils/file_size_formatter.dart';
import '../../../models/recording_model.dart';
import '../../../services/storage_service.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<RecordingModel> _recordings = [];
  bool _isLoading = true;
  final Set<String> _selected = {};
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();
    _loadRecordings();
  }

  Future<void> _loadRecordings() async {
    final storage = context.read<StorageService>();
    final recordings = await storage.refreshRecordings();
    if (mounted) {
      setState(() {
        _recordings = recordings;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSelecting
            ? Text('${_selected.length} selected')
            : const Text('Recordings'),
        leading: _isSelecting
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  _isSelecting = false;
                  _selected.clear();
                }),
              )
            : const BackButton(),
        actions: [
          if (_isSelecting && _selected.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _shareSelected,
              tooltip: 'Share',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteSelected,
              tooltip: 'Delete',
            ),
          ] else if (!_isSelecting && _recordings.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.checklist_outlined),
              onPressed: () => setState(() => _isSelecting = true),
              tooltip: 'Select',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recordings.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadRecordings,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _recordings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final recording = _recordings[index];
                      return _RecordingTile(
                        recording: recording,
                        isSelected: _selected.contains(recording.id),
                        isSelecting: _isSelecting,
                        onTap: () => _onTileTap(recording),
                        onLongPress: () => _onTileLongPress(recording),
                        onDelete: () => _deleteSingle(recording),
                        onShare: () => _shareSingle(recording),
                      )
                          .animate()
                          .fadeIn(delay: (index * 50).ms, duration: 300.ms)
                          .slideX(
                            begin: 0.05,
                            delay: (index * 50).ms,
                            duration: 300.ms,
                            curve: Curves.easeOut,
                          );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 72,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            'No Recordings Yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your recordings will appear here.',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.fiber_manual_record),
            label: const Text('Start Recording'),
          ),
        ],
      ),
    );
  }

  void _onTileTap(RecordingModel recording) {
    if (_isSelecting) {
      setState(() {
        if (_selected.contains(recording.id)) {
          _selected.remove(recording.id);
          if (_selected.isEmpty) _isSelecting = false;
        } else {
          _selected.add(recording.id);
        }
      });
    } else {
      OpenFilex.open(recording.filePath);
    }
  }

  void _onTileLongPress(RecordingModel recording) {
    setState(() {
      _isSelecting = true;
      _selected.add(recording.id);
    });
  }

  Future<void> _deleteSingle(RecordingModel recording) async {
    final confirm = await _showDeleteDialog(count: 1);
    if (confirm != true) return;

    final storage = context.read<StorageService>();
    await storage.deleteRecording(recording.id);
    await _loadRecordings();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording deleted')),
      );
    }
  }

  Future<void> _deleteSelected() async {
    final confirm = await _showDeleteDialog(count: _selected.length);
    if (confirm != true) return;

    final storage = context.read<StorageService>();
    for (final id in _selected) {
      await storage.deleteRecording(id);
    }
    setState(() {
      _selected.clear();
      _isSelecting = false;
    });
    await _loadRecordings();
  }

  Future<void> _shareSingle(RecordingModel recording) async {
    await Share.shareXFiles(
      [XFile(recording.filePath)],
      subject: recording.fileName,
    );
  }

  Future<void> _shareSelected() async {
    final files = _recordings
        .where((r) => _selected.contains(r.id))
        .map((r) => XFile(r.filePath))
        .toList();
    await Share.shareXFiles(files);
  }

  Future<bool?> _showDeleteDialog({required int count}) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${count > 1 ? "$count recordings" : "recording"}?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _RecordingTile extends StatefulWidget {
  final RecordingModel recording;
  final bool isSelected;
  final bool isSelecting;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;
  final VoidCallback onShare;

  const _RecordingTile({
    required this.recording,
    required this.isSelected,
    required this.isSelecting,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
    required this.onShare,
  });

  @override
  State<_RecordingTile> createState() => _RecordingTileState();
}

class _RecordingTileState extends State<_RecordingTile> {
  String _fileSize = '—';

  @override
  void initState() {
    super.initState();
    _loadFileSize();
  }

  Future<void> _loadFileSize() async {
    final size = await FileSizeFormatter.fromFile(widget.recording.filePath);
    if (mounted) setState(() => _fileSize = size);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recording = widget.recording;
    final dateStr =
        DateFormat('MMM d, yyyy • h:mm a').format(recording.createdAt);

    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? AppTheme.recordingRed.withOpacity(0.1)
              : (isDark ? const Color(0xFF232328) : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isSelected
                ? AppTheme.recordingRed.withOpacity(0.5)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Thumbnail / Icon
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: widget.isSelecting
                    ? Container(
                        key: const ValueKey('checkbox'),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: widget.isSelected
                              ? AppTheme.recordingRed
                              : (isDark
                                  ? const Color(0xFF2C2C30)
                                  : const Color(0xFFF2F2F7)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          widget.isSelected
                              ? Icons.check_rounded
                              : Icons.check_box_outline_blank_rounded,
                          color: widget.isSelected ? Colors.white : Colors.grey,
                        ),
                      )
                    : Container(
                        key: const ValueKey('thumbnail'),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppTheme.recordingRed.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.play_circle_outline_rounded,
                          color: AppTheme.recordingRed,
                          size: 28,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recording.fileName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        _Chip(
                          icon: Icons.timer_outlined,
                          label: DurationFormatter.formatCompact(
                              recording.duration),
                        ),
                        _Chip(
                          icon: Icons.storage_outlined,
                          label: _fileSize,
                        ),
                        _Chip(
                          icon: Icons.hd_outlined,
                          label: recording.quality.toUpperCase(),
                        ),
                        if (recording.hasAudio)
                          _Chip(
                            icon: Icons.mic_outlined,
                            label: 'Audio',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Actions (only when not selecting)
              if (!widget.isSelecting)
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'share') widget.onShare();
                    if (action == 'delete') widget.onDelete();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'share',
                      child: Row(
                        children: [
                          Icon(Icons.share, size: 18),
                          SizedBox(width: 10),
                          Text('Share'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              size: 18, color: Colors.redAccent),
                          SizedBox(width: 10),
                          Text('Delete',
                              style: TextStyle(color: Colors.redAccent)),
                        ],
                      ),
                    ),
                  ],
                  icon: const Icon(Icons.more_vert, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C30) : const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.grey),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
