import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:frontend/services/user_API/user_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/widgets/gradient_text.dart';
import 'package:frontend/widgets/search_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactListScreen extends StatefulWidget {
  final void Function(Contact contact)? onContactTap;

  const ContactListScreen({Key? key, this.onContactTap}) : super(key: key);

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  List<Contact> _allContacts = [];
  List<Contact> _registeredContacts = [];
  List<Contact> _unregisteredContacts = [];
  List<Contact> _filteredRegisteredContacts = [];
  List<Contact> _filteredUnregisteredContacts = [];

  Set<String> _registeredNumbers = {};

  @override
  void initState() {
    super.initState();
    _fetchRegisteredNumbers();
  }

  Future<void> _fetchRegisteredNumbers() async {
    final response = await UserService().getAllUsers();

    if (response.statusCode == 200) {
      final List<dynamic> users = jsonDecode(response.body);

      final Set<String> numbers = users
          .where((user) => user['isRegistered'] == 1)
          .map<String>((user) => user['mobile_number'].toString())
          .toSet();

      setState(() {
        _registeredNumbers = numbers;
      });

      _loadContacts(); 
    } else {
      debugPrint('Failed to load users');
    }
  }

  Future<void> _loadContacts() async {
    if (await FlutterContacts.requestPermission()) {
      final contacts = await FlutterContacts.getContacts(withProperties: true);
      final List<Contact> registered = [];
      final List<Contact> unregistered = [];

      for (var contact in contacts) {
        if (contact.phones.isNotEmpty) {
          final phone = contact.phones.first.normalizedNumber;
          if (_registeredNumbers.contains(phone)) {
            registered.add(contact);
          } else {
            unregistered.add(contact);
          }
        } else {
          unregistered.add(contact);
        }
      }

      setState(() {
        _allContacts = contacts;
        _registeredContacts = registered;
        _unregisteredContacts = unregistered;
        _filteredRegisteredContacts = registered;
        _filteredUnregisteredContacts = unregistered;
      });
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Permission Denied'),
          content: const Text('Contacts permission is required to show contacts.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _filterContacts(String query) {
    final lowerQuery = query.toLowerCase();

    setState(() {
      _filteredRegisteredContacts = _registeredContacts
          .where((c) => c.displayName.toLowerCase().contains(lowerQuery))
          .toList();

      _filteredUnregisteredContacts = _unregisteredContacts
          .where((c) => c.displayName.toLowerCase().contains(lowerQuery))
          .toList();
    });
  }

  Future<void> _sendSMS(String number, String message) async {
    final cleanedNumber = number.replaceAll(RegExp(r'\s+'), '');

    final uri = Uri.parse('sms:$cleanedNumber?body=${Uri.encodeComponent(message)}');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Fluttertoast.showToast(msg: 'Could not open SMS app');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("contact_list".tr(), style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        leading: BackButton(color: Colors.white),
      ),
      body: Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.primaryGradient,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: CustomSearchBar(
                    onChanged: _filterContacts,
                    hintText: '${'search_contacts'.tr()}...',
                  ),
                ),
                Expanded(
                  child: _allContacts.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'registered_contacts'.tr(),
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            ...(_filteredRegisteredContacts.isEmpty
                              ? [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    child: Text(
                                      'no_registered_contacts'.tr(),
                                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                                    ),
                                  )
                                ]
                              : _filteredRegisteredContacts.map((contact) => _buildContactTile(contact, isRegistered: true)).toList()),

                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'invite_to_app'.tr(),
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            ..._filteredUnregisteredContacts.map((contact) => _buildContactTile(contact, isRegistered: false)),
                          ],
                        ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildContactTile(Contact contact, {required bool isRegistered}) {
    return ListTile(
      onTap: () {
        if (contact.phones.isEmpty) {
          Fluttertoast.showToast(msg: 'No number available for this contact');
          return;
        }

        if (widget.onContactTap != null) {
          widget.onContactTap!(contact); 
        }
      },
      leading: CircleAvatar(
        backgroundColor: Colors.white,
        child: Text(
          contact.displayName.isNotEmpty ? contact.displayName[0].toUpperCase() : '?',
          style: const TextStyle(color: Colors.black),
        ),
      ),
      title: Text(
        contact.displayName,
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        contact.phones.isNotEmpty ? contact.phones.first.number : 'no_number'.tr(),
        style: const TextStyle(color: Colors.white70),
      ),
      trailing: isRegistered
      ? null
      : GestureDetector(
          onTap: () {
            final number = contact.phones.first.number;
            const message = 'Hey! Check out this amazing app I’m using. Join me!';
            _sendSMS(number, message);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.transparent, 
              borderRadius: BorderRadius.circular(8), 
            ),
            child: GradientText(
              text: 'invite'.tr(),
              style: const TextStyle(fontWeight: FontWeight.bold),
              gradient: AppGradients.secondaryGradient,
            ),
          ),
        ),
    );
  }
}
