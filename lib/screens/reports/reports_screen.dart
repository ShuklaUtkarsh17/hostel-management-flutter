import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Future<Map<String, dynamic>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = context.read<FirestoreService>().getDashboardStats();
  }

  void _refresh() {
    setState(() {
      _statsFuture = context.read<FirestoreService>().getDashboardStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: FutureBuilder<Map<String, dynamic>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final stats = snapshot.data ?? {};
          final occupied = (stats['occupiedRooms'] ?? 0) as int;
          final available = (stats['availableRooms'] ?? 0) as int;
          final totalRooms = (stats['totalRooms'] ?? 0) as int;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  _StatCard(
                      label: 'Total Guests',
                      value: '${stats['totalGuests'] ?? 0}',
                      icon: Icons.people,
                      color: Colors.indigo),
                  _StatCard(
                      label: 'Total Bookings',
                      value: '${stats['totalBookings'] ?? 0}',
                      icon: Icons.event_note,
                      color: Colors.teal),
                  _StatCard(
                      label: 'Occupied Rooms',
                      value: '$occupied / $totalRooms',
                      icon: Icons.hotel,
                      color: Colors.orange),
                  _StatCard(
                      label: 'Revenue',
                      value:
                          '₹${(stats['totalRevenue'] ?? 0).toStringAsFixed(0)}',
                      icon: Icons.currency_rupee,
                      color: Colors.green),
                ],
              ),
              const SizedBox(height: 24),
              if (totalRooms > 0) ...[
                Text('Room Occupancy',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: [
                        PieChartSectionData(
                          value: occupied.toDouble(),
                          title: 'Occupied\n$occupied',
                          color: Colors.orange,
                          radius: 70,
                          titleStyle: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          value: available.toDouble(),
                          title: 'Available\n$available',
                          color: Colors.green,
                          radius: 70,
                          titleStyle: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child:
                      Center(child: Text('Add rooms to see occupancy stats')),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
