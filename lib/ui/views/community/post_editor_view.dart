import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/pet.dart';
import '../../../data/models/post.dart';
import '../../../data/repositories/community_repository.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../view_models/community_view_model.dart';
import '../../view_models/dashboard_view_model.dart';
import '../../view_models/pet_management_view_model.dart';

/// 글쓰기: 카테고리, 제목, 본문, 태그. 작성자는 고른 펫 이름("까까 보호자")으로 보인다.
class PostEditorView extends ConsumerStatefulWidget {
  const PostEditorView({super.key});

  @override
  ConsumerState<PostEditorView> createState() => _PostEditorViewState();
}

class _PostEditorViewState extends ConsumerState<PostEditorView> {
  PostCategory _category = PostCategory.question;
  late Pet? _pet = ref.read(currentPetProvider);
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _tags = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final title = _title.text.trim(), body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.editorErrEmpty)));
      return;
    }
    final pet = _pet;
    if (pet == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.trendsAddPetFirst)));
      return;
    }
    setState(() => _saving = true);
    try {
      final id = await ref
          .read(communityRepositoryProvider)
          .createPost(
            petName: pet.name,
            petSpecies: pet.species,
            category: _category,
            title: title,
            body: body,
            tags: parseTags(_tags.text),
          );
      ref.invalidate(postsProvider);
      if (mounted) context.pushReplacement('/community/post/$id');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pets = ref.watch(petsProvider).value ?? const <Pet>[];
    const border = UnderlineInputBorder(
      borderSide: BorderSide(color: kHairline),
    );
    // 앱 테마의 채움·테두리를 끄고 종이처럼 쓰는 입력 칸
    InputDecoration plain(String hint, {InputBorder line = border}) =>
        InputDecoration(
          hintText: hint,
          counterText: '',
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: line,
          enabledBorder: line,
          focusedBorder: line,
        );

    return Scaffold(
      backgroundColor: kCanvas,
      appBar: AppBar(
        backgroundColor: kCanvas,
        surfaceTintColor: Colors.transparent,
        title: Text(l.communityWrite, style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: _saving ? null : _post,
            child: Text(
              l.editorPost,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in PostCategory.values)
                ChoiceChip(
                  label: Text(postCategoryLabel(l, c)),
                  selected: _category == c,
                  showCheckmark: false,
                  selectedColor: kBrandBlueSoft,
                  backgroundColor: kCanvas,
                  side: BorderSide(
                    color: _category == c ? kBrandBlue : kHairline,
                  ),
                  labelStyle: TextStyle(
                    color: _category == c ? kBrandBlueDeep : kCharcoal,
                    fontSize: 13,
                  ),
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          if (_category == PostCategory.health)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                l.communityHealthNotice,
                style: const TextStyle(color: kBrandBlueDeep, fontSize: 12),
              ),
            ),
          TextField(
            controller: _title,
            maxLength: 100,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
            decoration: plain(l.editorTitleHint),
          ),
          TextField(
            controller: _body,
            minLines: 8,
            maxLines: null,
            maxLength: 5000,
            style: const TextStyle(fontSize: 15, height: 1.6, color: kInk),
            decoration: plain(l.editorBodyHint, line: InputBorder.none),
          ),
          TextField(controller: _tags, decoration: plain(l.editorTagsHint)),
          const SizedBox(height: 16),
          if (_pet != null) ...[
            Text(
              l.editorAs(_pet!.name),
              style: const TextStyle(color: kSlate, fontSize: 13),
            ),
            if (pets.length > 1) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (final p in pets)
                    ChoiceChip(
                      label: Text(p.name),
                      selected: _pet?.id == p.id,
                      showCheckmark: false,
                      selectedColor: kBrandBlueSoft,
                      backgroundColor: kCanvas,
                      side: BorderSide(
                        color: _pet?.id == p.id ? kBrandBlue : kHairline,
                      ),
                      labelStyle: TextStyle(
                        color: _pet?.id == p.id ? kBrandBlueDeep : kCharcoal,
                        fontSize: 13,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _pet = p),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
