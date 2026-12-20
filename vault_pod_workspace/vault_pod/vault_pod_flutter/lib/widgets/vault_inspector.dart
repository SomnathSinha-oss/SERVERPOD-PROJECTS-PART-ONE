// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/vault_controller.dart';
import '../models/vault_models.dart';
import '../theme/vault_theme.dart';

/// Collapsible right context panel displaying Backlinks, Outgoing `[[wikilinks]]`
/// (with one-click creation for unresolved targets), and note metadata.
class VaultInspector extends StatelessWidget {
  const VaultInspector({
    super.key,
    required this.controller,
    required this.onCollapse,
    this.onNavigate,
  });

  final VaultController controller;
  final VoidCallback onCollapse;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final c = controller;
    final note = c.activeNote;
    final backlinks = c.backlinksForActiveNote;
    final outgoing = c.outgoingLinksForActiveNote;

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: v.surfaceWell,
        border: Border(left: BorderSide(color: v.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
            child: Row(
              children: [
                Icon(Icons.hub_outlined, size: 16, color: v.wikilink),
                const SizedBox(width: 7),
                Text(
                  'Context',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const Spacer(),
                Tooltip(
                  message: 'Collapse Inspector (Ctrl+Shift+I)',
                  child: IconButton(
                    icon: const Icon(
                      Icons.keyboard_double_arrow_right_rounded,
                      size: 18,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: onCollapse,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: v.border, height: 1),

          if (note == null)
            Expanded(
              child: Center(
                child: Text(
                  'Select a note to inspect links.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
                children: [
                  // Backlinks Section
                  _InspectorSectionHeader(
                    icon: Icons.south_west_rounded,
                    label: 'BACKLINKS',
                    count: backlinks.length,
                    accentColor: v.wikilink,
                  ),
                  const SizedBox(height: 8),
                  if (backlinks.isEmpty)
                    const _InspectorEmptyHint(
                      text: 'No other notes link to this note yet.',
                    )
                  else
                    for (final entry in backlinks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _BacklinkCard(
                          entry: entry,
                          onTap: () {
                            c.selectNote(entry.sourceNote.id);
                            onNavigate?.call();
                          },
                        ),
                      ),

                  const SizedBox(height: 20),

                  // Outgoing Links Section
                  _InspectorSectionHeader(
                    icon: Icons.north_east_rounded,
                    label: 'OUTGOING LINKS',
                    count: outgoing.length,
                    accentColor: v.accent,
                  ),
                  const SizedBox(height: 8),
                  if (outgoing.isEmpty)
                    const _InspectorEmptyHint(
                      text: 'Use [[Note Title]] to link to other notes.',
                    )
                  else
                    for (final link in outgoing)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _OutgoingLinkCard(
                          link: link,
                          onOpen: () {
                            final resolved = link.resolvedNote;
                            if (resolved != null) {
                              c.selectNote(resolved.id);
                              onNavigate?.call();
                            }
                          },
                          onCreate: () {
                            c.openOrCreateWikilink(link.targetTitle);
                            onNavigate?.call();
                          },
                        ),
                      ),

                  const SizedBox(height: 20),

                  // Note Metadata Section
                  _InspectorSectionHeader(
                    icon: Icons.info_outline_rounded,
                    label: 'NOTE INFO',
                    accentColor: v.textMuted,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: v.surface,
                      borderRadius: VaultRadii.mdAll,
                      border: Border.all(color: v.border, width: 1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatTile(
                                label: 'Words',
                                value: '${note.wordCount}',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: v.border,
                            ),
                            Expanded(
                              child: _StatTile(
                                label: 'Chars',
                                value: '${note.charCount}',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: v.border,
                            ),
                            Expanded(
                              child: _StatTile(
                                label: 'Read',
                                value: '${note.readingMinutes}m',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(color: v.border, height: 1),
                        const SizedBox(height: 10),
                        _MetaRow(
                          label: 'Updated',
                          value: VaultTextUtils.formatTimestamp(note.updatedAt),
                        ),
                        const SizedBox(height: 6),
                        _MetaRow(
                          label: 'Created',
                          value: VaultTextUtils.formatTimestamp(note.createdAt),
                        ),
                        const SizedBox(height: 6),
                        _MetaRow(
                          label: 'Status',
                          value: note.isPinned ? 'Pinned' : 'Standard',
                          valueColor: note.isPinned ? v.pin : v.textSecondary,
                        ),
                      ],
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

class _InspectorSectionHeader extends StatelessWidget {
  const _InspectorSectionHeader({
    required this.icon,
    required this.label,
    required this.accentColor,
    this.count,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Row(
      children: [
        Icon(icon, size: 13, color: accentColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 0.9,
            color: v.textMuted,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: v.surface,
              borderRadius: VaultRadii.pillAll,
              border: Border.all(color: v.border, width: 1),
            ),
            child: Text(
              '$count',
              style: v.badgeLabelStyle.copyWith(
                fontSize: 10,
                color: v.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _InspectorEmptyHint extends StatelessWidget {
  const _InspectorEmptyHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: v.surface.withValues(alpha: 0.5),
        borderRadius: VaultRadii.mdAll,
        border: Border.all(color: v.border, width: 1),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: v.textMuted,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _BacklinkCard extends StatelessWidget {
  const _BacklinkCard({
    required this.entry,
    required this.onTap,
  });

  final BacklinkEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: VaultRadii.mdAll,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: v.surface,
            borderRadius: VaultRadii.mdAll,
            border: Border.all(color: v.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 13,
                    color: v.wikilink,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      entry.sourceNote.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 12.5,
                        color: v.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 12,
                    color: v.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                entry.contextLine,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.2,
                  color: v.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutgoingLinkCard extends StatelessWidget {
  const _OutgoingLinkCard({
    required this.link,
    required this.onOpen,
    required this.onCreate,
  });

  final OutgoingLink link;
  final VoidCallback onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final resolved = link.isResolved;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: resolved ? v.surface : v.syncOfflineBg.withValues(alpha: 0.7),
        borderRadius: VaultRadii.mdAll,
        border: Border.all(
          color: resolved
              ? v.border
              : v.syncOfflineBorder.withValues(alpha: 0.9),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            resolved ? Icons.link_rounded : Icons.link_off_rounded,
            size: 14,
            color: resolved ? v.wikilink : v.syncOffline,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: InkWell(
              onTap: resolved ? onOpen : onCreate,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    link.targetTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 12.2,
                      color: resolved ? v.wikilink : v.syncOffline,
                    ),
                  ),
                  if (!resolved)
                    Text(
                      'Unresolved link',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        color: v.syncOffline.withValues(alpha: 0.8),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!resolved)
            InkWell(
              onTap: onCreate,
              borderRadius: VaultRadii.smAll,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: v.syncOffline.withValues(alpha: 0.16),
                  borderRadius: VaultRadii.smAll,
                  border: Border.all(
                    color: v.syncOffline.withValues(alpha: 0.45),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Create',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: v.syncOffline,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: Icon(
                Icons.open_in_new_rounded,
                size: 14,
                color: v.textMuted,
              ),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
              padding: EdgeInsets.zero,
              onPressed: onOpen,
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Column(
      children: [
        Text(
          value,
          style: v.badgeLabelStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: v.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 10.5,
            color: v.textMuted,
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Row(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11.2,
            color: v.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: v.badgeLabelStyle.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: valueColor ?? v.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
