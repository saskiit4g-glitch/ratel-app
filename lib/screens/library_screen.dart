import 'package:flutter/material.dart';
import '../data/library_books_data.dart';
import '../services/app_settings_service.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: kLibraryBooks.length,
      itemBuilder: (context, index) {
        final book = kLibraryBooks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: book.color,
              child: Icon(book.icon, color: Colors.white, size: 28),
            ),
            title: Text(book.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            subtitle: Text(book.subtitle, style: const TextStyle(fontSize: 14)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
            onTap: () {
              AppSettingsService.saveLastActivity(book.title);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
              );
            },
          ),
        );
      },
    );
  }
}

class BookDetailScreen extends StatelessWidget {
  final LibraryBook book;

  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: book.color,
        foregroundColor: Colors.white,
        title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: book.sections.length,
        itemBuilder: (context, index) {
          final sec = book.sections[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    sec.heading,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: book.color),
                  ),
                  const Divider(),
                  Text(
                    sec.body,
                    style: const TextStyle(fontSize: 19, height: 1.8),
                  ),
                  if (sec.israiliyyatNote != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.08),
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        sec.israiliyyatNote!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
