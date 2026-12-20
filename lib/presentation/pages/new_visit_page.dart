import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/visit.dart';
import '../cubit/visits_cubit.dart';
import '../cubit/visits_state.dart';

const _ink = Color(0xFF20243A);
const _muted = Color(0xFF82879B);
const _purple = Color(0xFF5664E9);

class NewVisitPage extends StatefulWidget {
  const NewVisitPage({super.key});
  @override
  State<NewVisitPage> createState() => _NewVisitPageState();
}

class _NewVisitPageState extends State<NewVisitPage> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  final _imagePicker = ImagePicker();
  VisitOutcome _outcome = VisitOutcome.sale;
  String? _photoPath;
  bool _isPickingPhoto = false;

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                Color(0xFFF0F2FF),
                Color(0xFFF8F9FD),
                Color(0xFFEEF8F8)
              ])),
          child: SafeArea(
              child: BlocListener<VisitsCubit, VisitsState>(
                  listener: (context, state) {
                    if (!state.isSaving &&
                        state.error == null &&
                        Navigator.of(context).canPop()) {
                      if (_shopController.text.isNotEmpty) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Visit saved on your phone')));
                      }
                    }
                  },
                  child: CustomScrollView(slivers: [
                    SliverPadding(
                        padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
                        sliver: SliverList.list(children: [
                          Row(children: [
                            IconButton(
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_rounded,
                                    color: _ink)),
                            const SizedBox(width: 5),
                            const Text('New visit',
                                style: TextStyle(
                                    color: _ink,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17))
                          ]),
                          const SizedBox(height: 21),
                          const Text('Make this stop\ncount.',
                              style: TextStyle(
                                  fontSize: 34,
                                  height: 1.12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.2,
                                  color: _ink)),
                          const SizedBox(height: 9),
                          const Text(
                              'Your visit is saved on this device, with or without internet.',
                              style: TextStyle(
                                  color: _muted, height: 1.4, fontSize: 14)),
                          const SizedBox(height: 24),
                          Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .78),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: .96)),
                                  boxShadow: [
                                    BoxShadow(
                                        color: const Color(0xFF414B77)
                                            .withValues(alpha: .04),
                                        blurRadius: 22,
                                        offset: const Offset(0, 8))
                                  ]),
                              child: Form(
                                  key: _formKey,
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const _FieldLabel('SHOP NAME'),
                                        const SizedBox(height: 9),
                                        TextFormField(
                                            controller: _shopController,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            decoration: _inputDecoration(
                                                'e.g. Green Leaf Market',
                                                Icons.storefront_outlined),
                                            validator: (value) =>
                                                value == null ||
                                                        value.trim().isEmpty
                                                    ? 'Enter a shop name'
                                                    : null),
                                        const SizedBox(height: 21),
                                        const _FieldLabel('VISIT OUTCOME'),
                                        const SizedBox(height: 9),
                                        ...VisitOutcome.values.map((item) =>
                                            _OutcomeOption(
                                                outcome: item,
                                                selected: _outcome == item,
                                                onTap: () => setState(
                                                    () => _outcome = item))),
                                        const SizedBox(height: 13),
                                        const _FieldLabel(
                                            'A NOTE  ·  OPTIONAL'),
                                        const SizedBox(height: 9),
                                        TextFormField(
                                            controller: _noteController,
                                            minLines: 3,
                                            maxLines: 5,
                                            textCapitalization:
                                                TextCapitalization.sentences,
                                            decoration: _inputDecoration(
                                                'Anything to remember about this visit?',
                                                Icons.edit_note_rounded)),
                                        const SizedBox(height: 20),
                                        const _FieldLabel('SHOP FRONT PHOTO'),
                                        const SizedBox(height: 9),
                                        if (_photoPath == null)
                                          Row(children: [
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: _isPickingPhoto
                                                    ? null
                                                    : () => _pickPhoto(
                                                        ImageSource.camera),
                                                icon: const Icon(
                                                    Icons.camera_alt_outlined),
                                                label: const Text('Capture'),
                                                style: _photoButtonStyle(),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: _isPickingPhoto
                                                    ? null
                                                    : () => _pickPhoto(
                                                        ImageSource.gallery),
                                                icon: const Icon(Icons
                                                    .photo_library_outlined),
                                                label: const Text('Choose'),
                                                style: _photoButtonStyle(),
                                              ),
                                            ),
                                          ])
                                        else
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF7F8FD),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFFE6E8F2)),
                                            ),
                                            child: Row(children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(11),
                                                child: Image.file(
                                                  File(_photoPath!),
                                                  width: 76,
                                                  height: 68,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              const SizedBox(width: 11),
                                              const Expanded(
                                                child: Text(
                                                  'Shop photo attached',
                                                  style: TextStyle(
                                                      color: _ink,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 12),
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Remove photo',
                                                onPressed: _removePhoto,
                                                icon: const Icon(
                                                    Icons.close_rounded,
                                                    color: _muted),
                                              ),
                                            ]),
                                          ),
                                      ]))),
                          const SizedBox(height: 16),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFE9F5F1)
                                      .withValues(alpha: .75),
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(color: Colors.white)),
                              child: const Row(children: [
                                Icon(Icons.lock_outline_rounded,
                                    size: 18, color: Color(0xFF269D78)),
                                SizedBox(width: 9),
                                Expanded(
                                    child: Text(
                                        'Saved locally first. Syncs when the internet is available.',
                                        style: TextStyle(
                                            color: Color(0xFF387B67),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)))
                              ])),
                          const SizedBox(height: 20),
                          BlocBuilder<VisitsCubit, VisitsState>(
                            builder: (context, state) => Column(
                              children: [
                                if (state.error != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Text(state.error!,
                                        style:
                                            const TextStyle(color: Colors.red)),
                                  ),
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton.icon(
                                    onPressed: state.isSaving ? null : _save,
                                    icon: state.isSaving
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white))
                                        : const Icon(Icons.check_rounded),
                                    label: Text(
                                        state.isSaving
                                            ? 'Saving visit...'
                                            : 'Save visit',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _purple,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(18)),
                                      elevation: 4,
                                      shadowColor:
                                          _purple.withValues(alpha: .24),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ])),
                  ]))),
        ),
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<VisitsCubit>().addVisit(
        shopName: _shopController.text,
        outcome: _outcome,
        note: _noteController.text,
        photoPath: _photoPath);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _isPickingPhoto = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 75,
      );
      if (picked == null) return;

      final compressedPhoto =
          await compute(_compressPhotoForFirestore, await picked.readAsBytes());
      final supportDirectory = await getApplicationSupportDirectory();
      final photoDirectory =
          Directory(p.join(supportDirectory.path, 'visit_photos'));
      await photoDirectory.create(recursive: true);
      final storedPhoto = await File(p.join(
        photoDirectory.path,
        'shop_${DateTime.now().microsecondsSinceEpoch}.jpg',
      )).writeAsBytes(compressedPhoto, flush: true);

      if (!mounted) return;
      final previousPath = _photoPath;
      setState(() => _photoPath = storedPhoto.path);
      if (previousPath != null) {
        final previousPhoto = File(previousPath);
        if (await previousPhoto.exists()) await previousPhoto.delete();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not attach this photo. Please try again.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    final photoPath = _photoPath;
    setState(() => _photoPath = null);
    if (photoPath == null) return;
    final photo = File(photoPath);
    if (await photo.exists()) await photo.delete();
  }
}

ButtonStyle _photoButtonStyle() => OutlinedButton.styleFrom(
      foregroundColor: _purple,
      side: BorderSide(color: _purple.withValues(alpha: .25)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    );

Uint8List _compressPhotoForFirestore(Uint8List originalBytes) {
  final decoded = img.decodeImage(originalBytes);
  if (decoded == null) throw const FormatException('Unsupported image file.');

  final longestEdge = math.max(decoded.width, decoded.height);
  final scale = longestEdge > 1280 ? 1280 / longestEdge : 1.0;
  var resized = img.copyResize(
    decoded,
    width: math.max(1, (decoded.width * scale).round()),
    height: math.max(1, (decoded.height * scale).round()),
  );

  for (final quality in const [72, 62, 52, 42, 32, 22, 15]) {
    final jpeg = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    if (jpeg.length <= maxSyncedPhotoBytes) return jpeg;
    resized = img.copyResize(
      resized,
      width: math.max(1, (resized.width * .8).round()),
      height: math.max(1, (resized.height * .8).round()),
    );
  }
  throw StateError('Could not compress this photo small enough to sync.');
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(label,
      style: const TextStyle(
          color: _muted,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.25));
}

class _OutcomeOption extends StatelessWidget {
  const _OutcomeOption(
      {required this.outcome, required this.selected, required this.onTap});
  final VisitOutcome outcome;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final details = switch (outcome) {
      VisitOutcome.sale => (
          'Order placed',
          'A sale or restock order was made',
          Icons.shopping_bag_outlined
        ),
      VisitOutcome.followUp => (
          'Follow up needed',
          'Come back or get in touch',
          Icons.schedule_rounded
        ),
      VisitOutcome.noOrder => (
          'No order today',
          'Visited, but no order was placed',
          Icons.storefront_outlined
        )
    };
    return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFF0F1FF)
                        : Colors.white.withValues(alpha: .54),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: selected
                            ? _purple.withValues(alpha: .45)
                            : const Color(0xFFE9EAF0),
                        width: selected ? 1.4 : 1)),
                child: Row(children: [
                  Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                          color: selected
                              ? _purple.withValues(alpha: .11)
                              : const Color(0xFFF0F1F6),
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(details.$3,
                          color: selected ? _purple : _muted, size: 19)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(details.$1,
                            style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(details.$2,
                            style: const TextStyle(color: _muted, fontSize: 10))
                      ])),
                  Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? _purple : const Color(0xFFB8BBC7),
                      size: 20)
                ]))));
  }
}

InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFADB1C0), fontSize: 13),
    prefixIcon: Icon(icon, size: 19, color: _muted),
    filled: true,
    fillColor: Colors.white.withValues(alpha: .66),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE9EAF0))),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE9EAF0))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _purple, width: 1.4)),
    errorStyle: const TextStyle(fontSize: 11));
