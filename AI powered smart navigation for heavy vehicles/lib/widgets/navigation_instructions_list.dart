import 'package:flutter/material.dart';
import '../theme.dart';
import '../constants.dart';

class NavigationInstructionsList extends StatelessWidget {
  final List<String> instructions; // In real app, this would be a List<Step> model
  final VoidCallback onRecenter;

  const NavigationInstructionsList({
    super.key,
    required this.instructions,
    required this.onRecenter,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60, // Below the top bar
      left: 16,
      right: 16,
      child: Card(
        color: AppColors.surface.withValues(alpha: 0.95),
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Next Turn (Header)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                   const Icon(Icons.turn_right, color: Colors.white, size: 32),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: const [
                         Text(
                           "200 m",
                           style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                         ),
                         Text(
                           "Turn right onto Market St",
                           style: TextStyle(color: Colors.white70, fontSize: 16),
                           maxLines: 1,
                           overflow: TextOverflow.ellipsis,
                         ),
                       ],
                     ),
                   ),
                ],
              ),
            ),
            
            // Upcoming List (Expandable or just next 2)
            if (instructions.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 120),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: instructions.length > 3 ? 3 : instructions.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.straight, color: Colors.black54),
                      title: Text(instructions[index], style: const TextStyle(color: Colors.black87)),
                      trailing: Text("${(index + 1) * 2} min", style: const TextStyle(color: Colors.black54)),
                    );
                  },
                ),
              ),

             // Footer Controls
             Padding(
               padding: const EdgeInsets.all(8.0),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   TextButton.icon(
                     onPressed: () {
                        // Expansion logic could go here
                     },
                     icon: const Icon(Icons.list),
                     label: const Text("Show List"),
                   ),
                   TextButton.icon(
                     onPressed: onRecenter,
                     icon: const Icon(Icons.center_focus_strong),
                     label: const Text("Recenter"),
                   ),
                 ],
               ),
             )
          ],
        ),
      ),
    );
  }
}
