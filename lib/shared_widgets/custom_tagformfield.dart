import 'package:flutter/material.dart';

class CustomTagformfield extends StatefulWidget {
  const CustomTagformfield({
    super.key,
    this.decoration,
    this.onValueChanged,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.validator,
  });

  final InputDecoration? decoration;
  final ValueChanged<List<String>>? onValueChanged;
  final VoidCallback? onEditingComplete;
  final void Function(String)? onFieldSubmitted;
  final String? Function(String?)? validator;

  @override
  State<CustomTagformfield> createState() => _CustomTagformfieldState();
}

class _CustomTagformfieldState extends State<CustomTagformfield> {
  final List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        if (_tagController.text.isNotEmpty) {
          _addTags(_tagController.text);
        }
        widget.onEditingComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _tagController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addTags(String value) {
    final newTags = value
        .split(',')
        .map((e) => e.trim())
        .where((tag) => tag.isNotEmpty && !_tags.contains(tag))
        .toList();

    if (newTags.isNotEmpty) {
      setState(() {
        _tags.addAll(newTags);
        _tagController.clear();
      });
      widget.onValueChanged?.call(_tags);

      // 🔑 Keep focus so keyboard stays open
      FocusScope.of(context).requestFocus(_focusNode);
    }
  }

  void _removeTag(int index) {
    setState(() {
      _tags.removeAt(index);
    });
    widget.onValueChanged?.call(_tags);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _tagController,
          focusNode: _focusNode,
          decoration:
              widget.decoration ??
              const InputDecoration(
                hintText: 'Enter TAG separated with comma (,)',
              ),
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (value) {
            _addTags(value);
            widget.onFieldSubmitted?.call(value);
          },
          validator: widget.validator,
        ),
        const SizedBox(height: 8.0),
        if (_tags.isNotEmpty)
          Wrap(
            children: _tags
                .asMap()
                .entries
                .map((entry) => _buildChip(entry.value, entry.key))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildChip(String label, int index) {
    return Container(
      margin: const EdgeInsets.only(right: 4.0, top: 4.0, bottom: 4.0),
      child: Chip(
        label: Text(label),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32.0),
        ),
        deleteIcon: const Icon(Icons.remove_circle),
        onDeleted: () => _removeTag(index),
      ),
    );
  }
}
