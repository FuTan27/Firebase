import 'package:flutter/material.dart';
import '../../repositories/reservation_repository.dart';

class MyReservationsScreen extends StatelessWidget {
  final repo = ReservationRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt bàn của tôi')),
      body: FutureBuilder(
        future: repo.getReservationsByCustomer('demo_customer'),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reservations = snapshot.data!;
          return ListView.builder(
            itemCount: reservations.length,
            itemBuilder: (_, i) {
              final r = reservations[i];
              return ListTile(
                title: Text('Ngày: ${r.reservationDate.toDate()}'),
                subtitle: Text('Tổng: ${r.total}'),
                trailing: Text(r.status),
              );
            },
          );
        },
      ),
    );
  }
}
