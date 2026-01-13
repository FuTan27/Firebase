import 'package:flutter/material.dart';
import '../../repositories/reservation_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationScreen extends StatefulWidget {
  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final repo = ReservationRepository();
  DateTime selectedDate = DateTime.now();
  int guests = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt bàn')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              child: const Text('Chọn ngày'),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                  initialDate: selectedDate,
                );
                if (date != null) setState(() => selectedDate = date);
              },
            ),
            DropdownButton<int>(
              value: guests,
              items: [2, 4, 6, 8]
                  .map((e) => DropdownMenuItem(value: e, child: Text('$e khách')))
                  .toList(),
              onChanged: (v) => setState(() => guests = v!),
            ),
            ElevatedButton(
              onPressed: () async {
                await repo.createReservation(
                  'demo_customer',
                  Timestamp.fromDate(selectedDate),
                  guests,
                  null,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đặt bàn thành công')),
                );
              },
              child: const Text('Xác nhận'),
            )
          ],
        ),
      ),
    );
  }
}
