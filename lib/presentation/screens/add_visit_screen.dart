import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/visit_repository_impl.dart';
import '../../data/services/sync_service.dart';
import '../../domain/entities/visit.dart';
import '../controllers/todays_visits_controller.dart';

class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({super.key});

  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  static const outcomes = [
    'Interested',
    'Not Interested',
    'Order Placed',
    'Shop Closed',
    'Follow Up Required',
  ];

  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _noteController = TextEditingController();
  String? _outcome;
  bool _isSaving = false;

  @override
  void dispose() {
    _shopNameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final visit = Visit(
      id: const Uuid().v4(),
      shopName: _shopNameController.text.trim(),
      outcome: _outcome!,
      note: _noteController.text.trim(),
      createdAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
      retryCount: 0,
    );
    try {
      await Get.find<VisitRepositoryImpl>().saveVisit(visit);
      Get.find<TodaysVisitsController>().recordLocallySaved(visit);
      Get.back();
      unawaited(Get.find<SyncService>().syncEligibleVisits());
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      Get.snackbar(
        'Could not save visit',
        'Your visit was not saved locally. Please try again. $error',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: _isSaving ? null : Get.back,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: const Text('Add a visit'),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F1EC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.edit_location_alt_rounded,
                    color: AppTheme.teal,
                    size: 30,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Capture the details now. Your visit is saved on this device first.',
                      style: TextStyle(
                        color: AppTheme.ink,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('Shop name', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 9),
            TextFormField(
              controller: _shopNameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'e.g. Greenfield Grocers',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter the shop name'
                  : null,
            ),
            const SizedBox(height: 22),
            Text(
              'Visit outcome',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              value: _outcome,
              decoration: const InputDecoration(
                hintText: 'Select an outcome',
                prefixIcon: Icon(Icons.fact_check_outlined),
              ),
              items: outcomes
                  .map(
                    (outcome) =>
                        DropdownMenuItem(value: outcome, child: Text(outcome)),
                  )
                  .toList(),
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() => _outcome = value),
              validator: (value) => value == null ? 'Select an outcome' : null,
            ),
            const SizedBox(height: 22),
            Text('Notes', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 9),
            TextFormField(
              controller: _noteController,
              minLines: 4,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Add any useful details for your next visit…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isSaving ? 'Saving locally…' : 'Save visit'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.ink,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
