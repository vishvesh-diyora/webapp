import 'package:flutter/material.dart';
import 'package:webapp/features/export_admin/export_admin_ui.dart';
import 'package:webapp/features/templates/preview/shared/catalog_reel_video_player.dart';

/// Product reel slot — vertical preview like the storefront, not a raw URL field.
class ExportAdminReelSlot extends StatelessWidget {
  const ExportAdminReelSlot({
    super.key,
    required this.videoUrl,
    required this.onUrlChanged,
    this.onUploadVideo,
  });

  final String? videoUrl;
  final ValueChanged<String?> onUrlChanged;
  final Future<String?> Function()? onUploadVideo;

  static const _w = 96.0;
  static const _h = 152.0;

  bool get _has => videoUrl != null && videoUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reel video', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _openEditor(context),
              child: Container(
                width: _w,
                height: _h,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: _has
                    ? CatalogReelVideoPlayer(
                        url: videoUrl!,
                        placeholder: _placeholder(theme),
                        error: _errorPlaceholder(theme),
                      )
                    : _emptyReel(theme),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _has
                        ? 'Tap preview to change, upload, or remove'
                        : 'Upload a short video or paste a link (optional)',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => _openEditor(context),
                    icon: Icon(_has ? Icons.edit_outlined : Icons.video_library_outlined, size: 18),
                    label: Text(_has ? 'Edit reel' : 'Add reel'),
                  ),
                  if (_has)
                    TextButton(
                      onPressed: () => onUrlChanged(null),
                      child: const Text('Remove reel'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _emptyReel(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.play_circle_outline, size: 36, color: Colors.white70),
        const SizedBox(height: 6),
        Text('Add reel', style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _placeholder(ThemeData theme) => Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: theme.colorScheme.primary),
        ),
      );

  Widget _errorPlaceholder(ThemeData theme) => const Center(
        child: Icon(Icons.videocam_off_outlined, color: Colors.white54, size: 28),
      );

  Future<void> _openEditor(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        var draft = videoUrl ?? '';
        var uploading = false;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final previewUrl = draft.trim();
            Future<void> uploadFromDevice() async {
              final upload = onUploadVideo;
              if (upload == null || uploading) return;
              setSheetState(() => uploading = true);
              try {
                final url = await upload();
                if (url != null && url.trim().isNotEmpty) {
                  setSheetState(() => draft = url.trim());
                }
              } finally {
                if (ctx.mounted) setSheetState(() => uploading = false);
              }
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewPaddingOf(ctx).bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Reel video', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Upload an MP4 to your site media folder (recommended), or paste a direct video / Drive link.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      width: _w,
                      height: _h,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: previewUrl.isNotEmpty
                          ? CatalogReelVideoPlayer(
                              url: previewUrl,
                              placeholder: _placeholder(Theme.of(ctx)),
                              error: _errorPlaceholder(Theme.of(ctx)),
                            )
                          : _emptyReel(Theme.of(ctx)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (onUploadVideo != null)
                    FilledButton.tonalIcon(
                      onPressed: uploading ? null : uploadFromDevice,
                      icon: uploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file_outlined, size: 20),
                      label: Text(uploading ? 'Uploading…' : 'Upload video from device'),
                    ),
                  if (onUploadVideo != null) const SizedBox(height: 12),
                  ExportAdminTextField(
                    value: draft,
                    decoration: exportAdminInputDecoration(ctx, 'Video link (optional if you uploaded)'),
                    onChanged: (value) => setSheetState(() => draft = value),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      final v = draft.trim();
                      onUrlChanged(v.isEmpty ? null : v);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save reel'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}