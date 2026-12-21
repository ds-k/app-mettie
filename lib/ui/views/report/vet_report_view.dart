import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/cgm.dart';
import '../../../data/models/pet.dart';
import '../../../data/models/record.dart';
import '../../../data/models/share_link.dart';
import '../../../data/repositories/share_link_repository.dart';
import '../../../domain/vet_report.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../report/vet_report_pdf.dart';
import '../../view_models/cgm_view_model.dart';
import '../../view_models/dashboard_view_model.dart';

/// 펫의 공유 링크 목록 (최신순).
final shareLinksProvider = FutureProvider.autoDispose
    .family<List<ShareLink>, String>((ref, petId) {
      return ref.watch(shareLinkRepositoryProvider).fetch(petId);
    });

/// 수의사에게 보여 줄 리포트. 위에서 기간을 고르고, 가운데 PDF를 보고,
/// 아래에서 웹 대시보드 링크를 만든다. PDF 공유·인쇄는 앱바 아이콘에 둔다.
class VetReportView extends ConsumerStatefulWidget {
  final int initialDays;
  const VetReportView({super.key, this.initialDays = 14});

  @override
  ConsumerState<VetReportView> createState() => _VetReportViewState();
}

class _VetReportViewState extends ConsumerState<VetReportView> {
  late int _days = kReportPeriods.contains(widget.initialDays)
      ? widget.initialDays
      : 14;

  String _fileName(Pet pet) =>
      'mettie-${pet.name}-${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf';

  Future<Uint8List> _bytes(
    Pet pet,
    List<Record> records,
    List<CgmReading> cgm,
  ) async {
    final l = context.l10n;
    final report = VetReport.build(
      pet: pet,
      allRecords: records,
      now: DateTime.now(),
      days: _days,
      cgm: cgm,
    );
    return buildVetReportPdf(report, l, fonts: await loadVetReportFonts(l));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pet = ref.watch(currentPetProvider);
    final records = ref.watch(recordsStreamProvider).value ?? const <Record>[];
    final cgm = ref.watch(cgmReadingsProvider).value ?? const <CgmReading>[];

    return Scaffold(
      backgroundColor: kSurface,
      appBar: AppBar(
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
        title: Text(l.reportScreenTitle, style: const TextStyle(fontSize: 16)),
        actions: pet == null
            ? null
            : [
                IconButton(
                  tooltip: l.reportPrint,
                  icon: const Icon(
                    LucideIcons.printer,
                    size: 20,
                    color: kCharcoal,
                  ),
                  onPressed: () => Printing.layoutPdf(
                    name: _fileName(pet),
                    onLayout: (_) => _bytes(pet, records, cgm),
                  ),
                ),
                IconButton(
                  tooltip: l.reportSharePdf,
                  icon: const Icon(
                    LucideIcons.share2,
                    size: 20,
                    color: kCharcoal,
                  ),
                  onPressed: () async => Printing.sharePdf(
                    bytes: await _bytes(pet, records, cgm),
                    filename: _fileName(pet),
                  ),
                ),
                const SizedBox(width: 4),
              ],
      ),
      body: pet == null
          ? Center(
              child: Text(
                l.trendsAddPetFirst,
                style: const TextStyle(color: kSlate),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: SegmentedButton<int>(
                    segments: [
                      for (final d in kReportPeriods)
                        ButtonSegment(value: d, label: Text(l.periodDays(d))),
                    ],
                    selected: {_days},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() => _days = s.first),
                    style: SegmentedButton.styleFrom(
                      backgroundColor: kCanvas,
                      selectedBackgroundColor: kInk,
                      selectedForegroundColor: kOnDark,
                      foregroundColor: kCharcoal,
                      side: const BorderSide(color: kHairline),
                    ),
                  ),
                ),
                Expanded(
                  child: _Preview(
                    pet: pet,
                    records: records,
                    cgm: cgm,
                    days: _days,
                  ),
                ),
                _SharePanel(pet: pet, days: _days),
              ],
            ),
    );
  }
}

class _Preview extends StatelessWidget {
  final Pet pet;
  final List<Record> records;
  final List<CgmReading> cgm;
  final int days;
  const _Preview({
    required this.pet,
    required this.records,
    required this.cgm,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = DateTime.now();
    final report = VetReport.build(
      pet: pet,
      allRecords: records,
      now: now,
      days: days,
      cgm: cgm,
    );
    final stamp = DateFormat('yyyyMMdd').format(now);

    return PdfPreview(
      // 기간이나 기록이 바뀌면 다시 그린다
      key: ValueKey(
        '$days-${records.length}-${records.firstOrNull?.id}-${cgm.length}',
      ),
      build: (format) async =>
          buildVetReportPdf(report, l, fonts: await loadVetReportFonts(l)),
      initialPageFormat: PdfPageFormat.a4,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      // 공유·인쇄는 앱바 아이콘으로 옮겨 미리보기 아래 파란 도구줄을 없앤다
      useActions: false,
      pdfFileName: 'mettie-${pet.name}-$stamp.pdf',
      scrollViewDecoration: const BoxDecoration(color: kSurface),
      pdfPreviewPageDecoration: const BoxDecoration(
        color: kCanvas,
        boxShadow: [
          BoxShadow(color: Color(0x0F000000), blurRadius: 0, spreadRadius: 1),
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      loadingWidget: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: kSlate),
        ),
      ),
    );
  }
}

// ─── 폰트 ──────────────────────────────────────────────────────────────────
Future<VetReportFonts>? _baseFonts;

/// Pretendard는 앱에 들어 있다. 일본어 화면이면 Noto Sans JP를 받아 덧붙이고,
/// 받지 못하면(오프라인) 그대로 만든다. 그때 한자 일부는 빈칸으로 나올 수 있다.
Future<VetReportFonts> loadVetReportFonts(AppLocalizations l) async {
  final base = await (_baseFonts ??= () async {
    final regular = await rootBundle.load(
      'assets/fonts/pdf/Pretendard-Regular.ttf',
    );
    final bold = await rootBundle.load('assets/fonts/pdf/Pretendard-Bold.ttf');
    return VetReportFonts(base: pw.Font.ttf(regular), bold: pw.Font.ttf(bold));
  }());
  if (l.localeName != 'ja') return base;
  try {
    final jp = await PdfGoogleFonts.notoSansJPRegular().timeout(
      const Duration(seconds: 8),
    );
    return VetReportFonts(base: base.base, bold: base.bold, fallback: [jp]);
  } catch (_) {
    return base;
  }
}

// ─── 웹 대시보드 링크 ──────────────────────────────────────────────────────
class _SharePanel extends ConsumerStatefulWidget {
  final Pet pet;
  final int days;
  const _SharePanel({required this.pet, required this.days});

  @override
  ConsumerState<_SharePanel> createState() => _SharePanelState();
}

class _SharePanelState extends ConsumerState<_SharePanel> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage(context.l10n, e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() => _run(() async {
    await ref
        .read(shareLinkRepositoryProvider)
        .create(widget.pet.id, widget.days);
    ref.invalidate(shareLinksProvider(widget.pet.id));
  });

  Future<void> _copy(ShareLink link) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    await Clipboard.setData(ClipboardData(text: link.url));
    messenger.showSnackBar(SnackBar(content: Text(l.reportShareCopied)));
  }

  Future<void> _revoke(ShareLink link) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.reportShareRevokeTitle),
        content: Text(l.reportShareRevokeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            style: TextButton.styleFrom(foregroundColor: kBrandError),
            child: Text(l.reportShareRevoke),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await ref.read(shareLinkRepositoryProvider).revoke(link.id);
      ref.invalidate(shareLinksProvider(widget.pet.id));
      messenger.showSnackBar(SnackBar(content: Text(l.reportShareRevoked)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final linksAsync = ref.watch(shareLinksProvider(widget.pet.id));
    final now = DateTime.now();
    final active = linksAsync.value
        ?.where((s) => s.isActiveAt(now))
        .firstOrNull;

    const title = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      color: kInk,
    );
    const secondary = TextStyle(fontSize: 13, color: kSlate, height: 1.4);

    return Material(
      color: kCanvas,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: kHairline)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.reportShareTitle, style: title),
              const SizedBox(height: 4),
              if (active == null) ...[
                Text(l.reportShareBody(widget.days), style: secondary),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy || linksAsync.isLoading ? null : _create,
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: kOnDark,
                          ),
                        )
                      : const Icon(LucideIcons.link, size: 16),
                  label: Text(l.reportShareCreate),
                  style: FilledButton.styleFrom(
                    backgroundColor: kBrandBlue,
                    foregroundColor: kOnDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  l.reportShareStatus(
                    DateFormat.yMMMd(l.localeName).format(active.expiresAt),
                    active.viewCount,
                  ),
                  style: secondary,
                ),
                const SizedBox(height: 8),
                Text(
                  active.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: kCharcoal,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _copy(active),
                      icon: const Icon(LucideIcons.copy, size: 16),
                      label: Text(l.reportShareCopy),
                      style: FilledButton.styleFrom(
                        backgroundColor: kBrandBlue,
                        foregroundColor: kOnDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => launchUrl(
                        Uri.parse(active.url),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(LucideIcons.externalLink, size: 16),
                      label: Text(l.reportShareOpen),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kCharcoal,
                        side: const BorderSide(color: kHairline),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _revoke(active),
                      style: TextButton.styleFrom(foregroundColor: kSlate),
                      child: Text(l.reportShareRevoke),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
