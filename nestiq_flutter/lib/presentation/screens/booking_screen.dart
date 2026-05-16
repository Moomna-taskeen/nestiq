import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import '../providers/booking_provider.dart';
import '../../domain/entities/booking.dart';

class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.refresh(bookingsProvider),
      child: bookingsAsync.when(
        data: (list) {
          if (list.isEmpty) {
             return ListView(
               children: const [
                  SizedBox(height: 100),
                  Center(child: Text('No ongoing bookings found.', style: TextStyle(color: Colors.grey))),
               ]
             );
          }
          return ListView.separated(
             padding: const EdgeInsets.all(16),
             itemCount: list.length,
             separatorBuilder: (_, __) => const SizedBox(height: 16),
             itemBuilder: (context, index) {
                final b = list[index];
                
                Color statusColor;
                if (b.status == BookingStatus.confirmed) statusColor = Colors.green;
                else if (b.status == BookingStatus.pending) statusColor = Colors.orange;
                else statusColor = Colors.red;

                return Container(
                   decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                   ),
                   child: Column(
                      children: [
                         ListTile(
                            leading: ClipRRect(
                               borderRadius: BorderRadius.circular(8),
                               child: CachedNetworkImage(imageUrl: b.property.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
                            ),
                            title: Text(b.property.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(DateFormat('EEEE, MMM d — h:mm a').format(b.visitDate), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                         ),
                         const Divider(height: 1),
                         Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                  Chip(
                                     label: Text(b.status.name.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                                     backgroundColor: statusColor.withOpacity(0.1),
                                     side: BorderSide.none,
                                     padding: EdgeInsets.zero,
                                  ),
                                  if (b.status == BookingStatus.pending)
                                    TextButton(
                                       onPressed: () => ref.read(bookingsProvider.notifier).cancelBooking(b.id),
                                       child: const Text('Cancel Request', style: TextStyle(color: Colors.red)),
                                    )
                               ]
                            )
                         )
                      ]
                   )
                );
             }
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => const Center(child: Text('Error bounds mapping parameters.')),
      ),
    );
  }
}
