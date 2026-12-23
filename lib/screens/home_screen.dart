import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/app_assets.dart';
import '../core/app_colors.dart';
import '../models/contact_model.dart';
import '../widgets/add_contact_bottom_sheet.dart';
import '../widgets/contact_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _maxContacts = 6;
  final List<ContactModel> _contacts = [];

  Future<void> _openAddContactSheet() async {
    final newContact = await AddContactBottomSheet.show(context);
    if (newContact == null || !mounted) return;
    setState(() {
      _contacts.add(newContact);
    });
  }

  void _deleteContactAt(int index) {
    setState(() {
      _contacts.removeAt(index);
    });
  }

  void _deleteLastContact() {
    if (_contacts.isEmpty) return;
    setState(() {
      _contacts.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final showDeleteFab = _contacts.isNotEmpty;
    final showAddFab = _contacts.length < _maxContacts;

    return Scaffold(
      backgroundColor: AppColors.darkBlue,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 16, 16, 16),
              child: SvgPicture.asset(
                AppAssets.routeLogo,
                width: 117,
                height: 39,
              ),
            ),
            Expanded(
              child: _contacts.isEmpty
                  ? _buildEmptyState()
                  : _buildContactsGrid(),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (showDeleteFab)
            SizedBox(
              width: 56,
              height: 56,
              child: FloatingActionButton(
                heroTag: 'delete_last_fab',
                onPressed: _deleteLastContact,
                backgroundColor: AppColors.red,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SvgPicture.asset(
                  AppAssets.iconDeleteFab,
                  width: 16,
                  height: 20,
                ),
              ),
            ),
          if (showDeleteFab && showAddFab) const SizedBox(height: 8),
          if (showAddFab)
            SizedBox(
              width: 56,
              height: 56,
              child: FloatingActionButton(
                heroTag: 'add_contact_fab',
                onPressed: _openAddContactSheet,
                backgroundColor: AppColors.gold,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SvgPicture.asset(
                  AppAssets.iconAdd,
                  width: 24,
                  height: 24,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.emptyList,
              width: 320,
              height: 320,
              fit: BoxFit.contain,
            ),
            const Text(
              'There is No Contacts Added Here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 150),
      itemCount: _contacts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 177 / 286,
      ),
      itemBuilder: (context, index) {
        return ContactCard(
          contact: _contacts[index],
          onDelete: () => _deleteContactAt(index),
        );
      },
    );
  }
}
