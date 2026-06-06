import 'package:flutter/material.dart';

/// A very basic placeholder custom widget to use as a starting template.
/// Developers can add their own custom properties and layout logic here.
/// 
/// Steps to customize:
/// 1. Declare new properties inside this class (e.g., final String description;).
/// 2. Update the constructor parameters to include the new fields.
/// 3. Design and build your layout inside the [build] method.
class TemplateCustomWidget extends StatelessWidget {
  // 1. DEFINE YOUR CUSTOM PROPERTIES HERE.
  // These represent the inputs that your widget expects to receive.
  // Generally, they map directly to properties specified in the JSON schema.
  final String title;

  const TemplateCustomWidget({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // 2. BUILD YOUR CUSTOM UI REPRESENTATION HERE.
    // Modify this container, add columns, rows, or other widgets to represent
    // your custom GenUI component. You can also access theme colors, typography,
    // and context-aware elements here.
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        // Using semi-transparent background to fit into modern UI styles
        color: Colors.blueAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ),
    );
  }
}
