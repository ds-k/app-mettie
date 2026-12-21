import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/cgm.dart';
import '../../../data/repositories/cgm_repository.dart';
import '../../../domain/cgm.dart';
import '../../../l10n/l10n.dart';
import '../../view_models/cgm_view_model.dart';
import '../../view_models/dashboard_view_model.dart';
import '../../widgets/cgm_widgets.dart';
import '../../widgets/section_card.dart';

/// 리브레 연결: LibreLinkUp 계정으로 연결하고, 상태를 보고, 끊고, LibreView 파일을 가져온다.
class LibreConnectView extends ConsumerWidget {
  const LibreConnectView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final pet = ref.watch(currentPetProvider);
    final connection = ref.watch(cgmConnectionProvider);

    return Scaffold(
      backgroundColor: kSurface,
      appBar: AppBar(
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
        title: Text(l.cgmScreenTitle, style: const TextStyle(fontSize: 16)),
      ),
      body: pet == null
          ? Center(
              child: Text(
                l.trendsAddPetFirst,
                style: const TextStyle(color: kSlate),
              ),
            )
          : GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                children: [
                  if (!connection.hasValue)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (connection.value case final c?) ...[
                    _ConnectedCard(petId: pet.id, connection: c),
                    if (c.status == CgmConnectionStatus.reauthRequired) ...[
                      const SizedBox(height: 12),
                      _ConnectForm(petId: pet.id, reconnect: true),
                    ],
                  ] else ...[
                    const _Intro(),
                    const SizedBox(height: 12),
                    _ConnectForm(petId: pet.id, reconnect: false),
                  ],
                  const SizedBox(height: 12),
                  _ImportCard(petId: pet.id),
                ],
              ),
            ),
    );
  }
}

String cgmErrorText(AppLocalizations l, Object e) => switch (e) {
  CgmException(code: 'invalid_credentials') => l.cgmErrInvalidCredentials,
  CgmException(code: 'accept_terms') => l.cgmErrAcceptTerms,
  CgmException(code: 'verify_email') => l.cgmErrVerifyEmail,
  CgmException(code: 'no_shared_patients') => l.cgmErrNoShared,
  CgmException(code: 'rate_limited') => l.cgmErrRateLimited,
  CgmException(code: 'network') => l.commonNetworkError,
  _ => l.cgmErrUnavailable,
};

void _snack(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), backgroundColor: error ? kBrandError : null),
  );
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget step(int n, String title, String body) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: kBrandBlueSoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$n',
              style: const TextStyle(
                color: kBrandBlueDeep,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    color: kCharcoal,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.activity, color: kBrandBlue, size: 22),
          const SizedBox(height: 8),
          Text(
            l.cgmIntroTitle,
            style: const TextStyle(
              color: kInk,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.cgmIntroBody,
            style: const TextStyle(color: kSlate, fontSize: 13, height: 1.45),
          ),
          step(1, l.cgmStep1Title, l.cgmStep1Body),
          step(2, l.cgmStep2Title, l.cgmStep2Body),
          step(3, l.cgmStep3Title, l.cgmStep3Body),
        ],
      ),
    );
  }
}

class _ConnectForm extends ConsumerStatefulWidget {
  final String petId;
  final bool reconnect;
  const _ConnectForm({required this.petId, required this.reconnect});

  @override
  ConsumerState<_ConnectForm> createState() => _ConnectFormState();
}

class _ConnectFormState extends ConsumerState<_ConnectForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _agreed = widget.reconnect;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_busy &&
      _agreed &&
      _email.text.trim().contains('@') &&
      _password.text.isNotEmpty;

  Future<void> _submit({String? patientId}) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(cgmRepositoryProvider)
          .connect(
            petId: widget.petId,
            email: _email.text.trim(),
            password: _password.text,
            patientId: patientId,
          );
      if (!mounted) return;
      switch (result) {
        case CgmConnected(:final imported):
          _password.clear();
          _snack(context, l.cgmConnected(imported));
        case CgmChoosePatient(:final patients):
          setState(() => _busy = false);
          final picked = await showModalBottomSheet<String>(
            context: context,
            useRootNavigator: true,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title: Text(
                      l.cgmChooseTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(l.cgmChooseHint),
                  ),
                  for (final p in patients)
                    ListTile(
                      leading: const Icon(LucideIcons.user, size: 20),
                      title: Text(p.name.isEmpty ? '—' : p.name),
                      onTap: () => Navigator.pop(ctx, p.id),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
          if (picked != null && mounted) await _submit(patientId: picked);
          return;
      }
    } catch (e) {
      if (mounted) _snack(context, cgmErrorText(l, e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SectionCard(
      title: widget.reconnect ? l.cgmStatusReauth : l.cgmStep3Title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.reconnect)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l.cgmReauthHint,
                style: const TextStyle(color: kCharcoal, fontSize: 13),
              ),
            ),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l.cgmEmail),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _password,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: l.cgmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 18,
                  color: kSlate,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _canSubmit ? _submit() : null,
          ),
          if (!widget.reconnect) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(kRadiusMd),
              ),
              child: Text(
                l.cgmConsent,
                style: const TextStyle(
                  color: kCharcoal,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ),
            // 카드 배경 위라 ListTile 대신 직접 줄을 만든다
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _agreed = !_agreed),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _agreed,
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        l.cgmConsentCheck,
                        style: const TextStyle(fontSize: 14, color: kInk),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else
            const SizedBox(height: 14),
          FilledButton(
            onPressed: _canSubmit ? () => _submit() : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kRadiusMd),
              ),
            ),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: kOnDark,
                    ),
                  )
                : Text(l.cgmConnect),
          ),
        ],
      ),
    );
  }
}

class _ConnectedCard extends ConsumerStatefulWidget {
  final String petId;
  final CgmConnection connection;
  const _ConnectedCard({required this.petId, required this.connection});

  @override
  ConsumerState<_ConnectedCard> createState() => _ConnectedCardState();
}

class _ConnectedCardState extends ConsumerState<_ConnectedCard> {
  bool _syncing = false;

  Future<void> _sync() async {
    final l = context.l10n;
    setState(() => _syncing = true);
    try {
      final n = await ref.read(cgmRepositoryProvider).syncNow(widget.petId);
      if (mounted) _snack(context, l.cgmSynced(n));
    } catch (e) {
      if (mounted) _snack(context, cgmErrorText(l, e), error: true);
    }
    if (mounted) setState(() => _syncing = false);
  }

  Future<void> _disconnect() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.cgmDisconnect),
        content: Text(l.cgmDisconnectConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l.cgmDisconnect,
              style: const TextStyle(color: kBrandError),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(cgmRepositoryProvider).disconnect(widget.petId);
    } catch (e) {
      if (mounted) _snack(context, cgmErrorText(l, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = widget.connection;
    final readings = ref.watch(cgmReadingsProvider).value ?? const [];
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final latest = readings.isEmpty ? null : readings.first;
    final (label, color, soft) = switch (c.status) {
      CgmConnectionStatus.active => (
        l.cgmStatusActive,
        kStatusOk,
        kStatusOkSoft,
      ),
      CgmConnectionStatus.reauthRequired => (
        l.cgmStatusReauth,
        kStatusError,
        kStatusErrorSoft,
      ),
      CgmConnectionStatus.error => (
        l.cgmStatusError,
        kStatusWarn,
        kStatusWarnSoft,
      ),
    };

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.activity, color: kBrandBlue, size: 20),
              const SizedBox(width: 8),
              const Text(
                'FreeStyle Libre',
                style: TextStyle(
                  color: kInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(kRadiusFull),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (c.patientName?.isNotEmpty ?? false)
            _line(LucideIcons.user, l.cgmSharedBy(c.patientName!)),
          if (c.accountHint != null)
            _line(LucideIcons.atSign, l.cgmAccount(c.accountHint!)),
          if (c.lastSyncedAt != null)
            _line(
              LucideIcons.refreshCw,
              l.cgmLastSynced(cgmAgo(l, c.lastSyncedAt!, now)),
            ),
          if (c.status == CgmConnectionStatus.error)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.cgmErrorHint,
                style: const TextStyle(color: kStatusWarn, fontSize: 12.5),
              ),
            ),
          if (latest != null) ...[
            const SizedBox(height: 12),
            CgmValueRow(reading: latest, now: now),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (c.status != CgmConnectionStatus.reauthRequired)
                OutlinedButton.icon(
                  onPressed: _syncing ? null : _sync,
                  icon: _syncing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.refreshCw, size: 16),
                  label: Text(l.cgmSyncNow),
                ),
              const Spacer(),
              TextButton(
                onPressed: _disconnect,
                style: TextButton.styleFrom(foregroundColor: kSlate),
                child: Text(l.cgmDisconnect),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: kStone),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: kCharcoal, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}

class _ImportCard extends ConsumerStatefulWidget {
  final String petId;
  const _ImportCard({required this.petId});

  @override
  ConsumerState<_ImportCard> createState() => _ImportCardState();
}

class _ImportCardState extends ConsumerState<_ImportCard> {
  bool _busy = false;

  static String _decode(Uint8List bytes) {
    // LibreView는 UTF-8(BOM 포함)로 주지만, 엑셀로 다시 저장하면 UTF-16이 되기도 한다
    if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
      final units = <int>[
        for (var i = 2; i + 1 < bytes.length; i += 2)
          bytes[i] | bytes[i + 1] << 8,
      ];
      return String.fromCharCodes(units);
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  Future<void> _pick() async {
    final l = context.l10n;
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'txt'],
    );
    if (file == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final LibreViewImport parsed;
      try {
        parsed = parseLibreViewCsv(_decode(await file.readAsBytes()));
      } on LibreViewFormatException {
        if (mounted) _snack(context, l.cgmImportBadFile, error: true);
        return;
      }
      if (!mounted) return;
      if (parsed.readings.isEmpty) {
        _snack(context, l.cgmImportEmpty);
        return;
      }
      final fmt = DateFormat.yMd(l.localeName);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.cgmImportTitle),
          content: Text(
            l.cgmImportConfirm(
              parsed.readings.length,
              fmt.format(parsed.first!),
              fmt.format(parsed.last!),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.cgmImportAction),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      final n = await ref
          .read(cgmRepositoryProvider)
          .importReadings(widget.petId, parsed.readings);
      if (mounted) _snack(context, l.cgmImportDone(n));
    } catch (_) {
      if (mounted) _snack(context, l.commonNetworkError, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SectionCard(
      title: l.cgmImportTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.cgmImportHint,
            style: const TextStyle(color: kSlate, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _busy ? null : _pick,
            icon: _busy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.fileUp, size: 16),
            label: Text(l.cgmImportPick),
            style: TextButton.styleFrom(
              foregroundColor: kBrandBlueDeep,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
