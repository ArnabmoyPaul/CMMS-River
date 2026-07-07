import 'package:flutter/material.dart';

import '../../config/constants.dart';
import '../../data/models/feed_item.dart';
import 'photo_gallery_page.dart';

const _feedGreen = Color(0xFF006400);

/// Full view of one feed report: everything the card shows, un-truncated,
/// with all photos full-width and captioned.
class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({super.key, required this.item});

  final FeedItem item;

  String get _uploadedOn {
    final t = item.uploadedAt.toLocal();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final ampm = t.hour < 12 ? 'AM' : 'PM';
    return '${months[t.month - 1]} ${t.day}, ${t.year} — '
        '$h:${t.minute.toString().padLeft(2, '0')} $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final name = item.userName ?? item.userId;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: _feedGreen,
        foregroundColor: Colors.white,
        title: const Text('Report Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _Section(
            child: Row(children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: _feedGreen,
                child: name.isEmpty
                    ? const Icon(Icons.person, color: Colors.white)
                    : Text(name[0].toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(item.userId,
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 2),
                    Text(_uploadedOn,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ]),
          ),
          _Section(
            title: 'Shelter',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Chip(
                    label: Text(item.shelterCode,
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: _feedGreen,
                    visualDensity: VisualDensity.compact,
                  ),
                ]),
                if (item.shelterName != null) Text(item.shelterName!),
                if (item.district != null)
                  Text('District: ${item.district}',
                      style:
                          const TextStyle(fontSize: 13, color: Colors.grey)),
                if (item.hasLocation)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: _feedGreen),
                      const SizedBox(width: 4),
                      Text(
                          'X ${item.latitude!.toStringAsFixed(6)}  ·  '
                          'Y ${item.longitude!.toStringAsFixed(6)}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ]),
                  ),
              ],
            ),
          ),
          _Section(
            title: 'Task',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.majorTaskName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final s in item.subTaskNames)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(s, style: const TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          _Section(
            title: 'Comments',
            child: item.comments?.isNotEmpty ?? false
                ? Text(item.comments!)
                : const Text('No comments',
                    style: TextStyle(
                        color: Colors.grey, fontStyle: FontStyle.italic)),
          ),
          if (item.photoUrls.isNotEmpty)
            _Section(
              title: 'Photos (${item.photoCount})',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, url) in item.photoUrls.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PhotoGalleryPage(
                            urls: [
                              for (final u in item.photoUrls) '$apiBaseUrl$u'
                            ],
                            captions: item.photoCaptions,
                            initialIndex: i,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network('$apiBaseUrl$url',
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.broken_image,
                                        color: Colors.grey),
                                  )),
                        ),
                      ),
                    ),
                    if (item.captionAt(i).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(item.captionAt(i),
                            style: text.bodySmall!
                                .copyWith(color: Colors.grey.shade700)),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey)),
              const SizedBox(height: 8),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
