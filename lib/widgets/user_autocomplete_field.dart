import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UserAutocompleteField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final void Function(String username) onSelected;

  const UserAutocompleteField({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.onSelected,
  }) : super(key: key);

  @override
  State<UserAutocompleteField> createState() => _UserAutocompleteFieldState();
}

class _UserAutocompleteFieldState extends State<UserAutocompleteField> {
  List<String> suggestions = [];
  bool isLoading = false;
  Timer? _debounce;

  void _onChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (value.length >= 2) {
        setState(() => isLoading = true);
        final result = await fetchSuggestions(value);
        setState(() {
          suggestions = result;
          isLoading = false;
        });
      } else {
        setState(() => suggestions = []);
      }
    });
  }

  Future<List<String>> fetchSuggestions(String query) async {
    try {
      final response = await http.get(Uri.parse('https://votre-api.com/api/suggestions?q=$query&limit=8'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['suggestions'] != null) {
          return List<String>.from(data['suggestions'].map((u) => u['username']));
        }
      }
    } catch (e) {
      // ignore
    }
    return [];
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: widget.controller,
          decoration: InputDecoration(
            hintText: widget.hintText,
            suffixIcon: isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
          ),
          onChanged: _onChanged,
        ),
        if (suggestions.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                final username = suggestions[index];
                return ListTile(
                  title: Text(username),
                  onTap: () {
                    widget.controller.text = username;
                    widget.onSelected(username);
                    setState(() => suggestions = []);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
