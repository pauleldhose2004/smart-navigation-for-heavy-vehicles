import 'package:flutter/material.dart';
import '../models/place_model.dart';


class PlaceDetailsSheet extends StatelessWidget {
  // ... (Lines 6-168 unchanged)
  // Re-writing to fix the withOpacity at line 170 in original file and import at top

  final Place place;
  final VoidCallback onDirections;
  final VoidCallback onClose;

  const PlaceDetailsSheet({
    super.key,
    required this.place,
    required this.onDirections,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.45,
      minChildSize: 0.2,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.zero,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header (Name & Close)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        place.name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: onClose),
                  ],
                ),
              ),

              // Rating & Type
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Text(place.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const Icon(Icons.star_half, color: Colors.amber, size: 16),
                    Text(' (${place.reviewCount})', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: Colors.grey)),
                    const SizedBox(width: 8),
                    Text(place.type, style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),

              // Address & Open Status
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.address, style: TextStyle(color: Colors.grey[800])),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          place.isOpen ? 'Open' : 'Closed',
                          style: TextStyle(
                            color: place.isOpen ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(' • Closes ${place.closingTime}', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(Icons.directions, 'Directions', Colors.blue, true, onDirections),
                    _buildActionButton(Icons.bookmark_border, 'Save', Colors.blue, false, () {}),
                    _buildActionButton(Icons.share, 'Share', Colors.blue, false, () {}),
                    _buildActionButton(Icons.place, 'Nearby', Colors.blue, false, () {}),
                  ],
                ),
              ),

              const Divider(),

              // Mock Photos
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Photos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildMockPhoto(Colors.grey[300]!),
                          _buildMockPhoto(Colors.grey[400]!),
                          _buildMockPhoto(Colors.grey[300]!),
                          _buildMockPhoto(Colors.grey[400]!),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const Divider(),

              // Popular Times
              Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     const Text('Popular Times', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                     const SizedBox(height: 16),
                     SizedBox(
                       height: 100,
                       child: Row(
                         crossAxisAlignment: CrossAxisAlignment.end,
                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                         children: [
                           _buildBar(0.2, '6a'),
                           _buildBar(0.4, '9a'),
                           _buildBar(0.8, '12p', isCurrent: true),
                           _buildBar(0.6, '3p'),
                           _buildBar(0.5, '6p'),
                           _buildBar(0.3, '9p'),
                         ],
                       ),
                     ),
                     const SizedBox(height: 8),
                     const Text('Usually as busy as it gets', style: TextStyle(color: Colors.grey)),
                   ],
                 ),
              ),

              const Divider(),
              
              // Reviews
               Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                     const SizedBox(height: 12),
                    _buildReview('Alice M.', 5, 'Great stop for heavy trucks. Wide parking!'),
                    _buildReview('Bob T.', 4, 'Good food but coffee was cold.'),
                    _buildReview('Charlie D.', 5, 'Clean restrooms and fast diesel pumps.'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, bool isPrimary, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isPrimary ? color : Colors.white,
              shape: BoxShape.circle,
              border: isPrimary ? null : Border.all(color: Colors.grey[300]!),
              boxShadow: isPrimary ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))] : null,
            ),
            child: Icon(icon, color: isPrimary ? Colors.white : color),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isPrimary ? color : Colors.grey[700],
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockPhoto(Color color) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(child: Icon(Icons.photo, color: Colors.white)),
    );
  }

  Widget _buildBar(double heightFactor, String label, {bool isCurrent = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 8,
          height: 60 * heightFactor,
          decoration: BoxDecoration(
            color: isCurrent ? Colors.blue : Colors.blue.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildReview(String user, int rating, String text) {
     return Padding(
       padding: const EdgeInsets.only(bottom: 16),
       child: Row(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           CircleAvatar(backgroundColor: Colors.grey[200], child: Text(user[0])),
           const SizedBox(width: 12),
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Row(
                   children: [
                     Text(user, style: const TextStyle(fontWeight: FontWeight.bold)),
                     const SizedBox(width: 8),
                     Text('• 2d ago', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                   ],
                 ),
                 Row(
                   children: List.generate(5, (index) => Icon(
                     index < rating ? Icons.star : Icons.star_border,
                     size: 14, 
                     color: Colors.amber
                   )),
                 ),
                 const SizedBox(height: 4),
                 Text(text, style: TextStyle(color: Colors.grey[800])),
               ],
             ),
           ),
         ],
       ),
     );
  }
}
