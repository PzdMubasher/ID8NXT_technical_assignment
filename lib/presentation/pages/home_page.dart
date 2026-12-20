import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/visit.dart';
import '../cubit/visits_cubit.dart';
import '../cubit/visits_state.dart';
import 'new_visit_page.dart';

const _ink = Color(0xFF20243A);
const _muted = Color(0xFF82879B);
const _purple = Color(0xFF5664E9);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0F2FF),
                  Color(0xFFF8F9FD),
                  Color(0xFFEEF8F8)
                ]),
          ),
          child: SafeArea(
              child: _tab == 0 ? const _TodayView() : const _OverviewView()),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .76),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: .9)),
                ),
                child: NavigationBar(
                  height: 68,
                  backgroundColor: Colors.transparent,
                  indicatorColor: const Color(0xFFE9EBFF),
                  selectedIndex: _tab,
                  onDestinationSelected: (value) =>
                      setState(() => _tab = value),
                  destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.checklist_rounded), label: 'Today'),
                    NavigationDestination(
                        icon: Icon(Icons.insights_rounded), label: 'Overview'),
                  ],
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: _tab == 0
            ? FloatingActionButton.extended(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const NewVisitPage())),
                backgroundColor: _purple,
                foregroundColor: Colors.white,
                elevation: 8,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Log a visit',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      );
}

class _TodayView extends StatelessWidget {
  const _TodayView();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VisitsCubit, VisitsState>(builder: (context, state) {
        final now = DateTime.now();
        final date =
            '${_weekday(now.weekday)}, ${_month(now.month)} ${now.day}';
        return CustomScrollView(slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 130),
            sliver: SliverList.list(children: [
              Row(children: [
                Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                              color: _purple.withValues(alpha: .08),
                              blurRadius: 16)
                        ]),
                    child: const Icon(Icons.wb_sunny_rounded,
                        color: Color(0xFFF0A23E), size: 22)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('FIELD NOTES',
                      style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.8)),
                  const SizedBox(height: 3),
                  Text(date,
                      style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 14))
                ]),
                const Spacer(),
                Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .7),
                        shape: BoxShape.circle),
                    child:
                        const Icon(Icons.person_outline_rounded, color: _ink)),
              ]),
              const SizedBox(height: 28),
              const Text('Your day,\non the ground.',
                  style: TextStyle(
                      fontSize: 34,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      color: _ink)),
              const SizedBox(height: 9),
              const Text('Every stop captured. Even offline.',
                  style: TextStyle(color: _muted, fontSize: 15)),
              const SizedBox(height: 25),
              _SummaryCard(state: state),
              const SizedBox(height: 28),
              Row(children: [
                const Text('Today’s visits',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _ink)),
                const SizedBox(width: 8),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(10)),
                    child: Text('${state.visits.length}',
                        style: const TextStyle(
                            color: _purple,
                            fontSize: 12,
                            fontWeight: FontWeight.w800))),
                const Spacer(),
                IconButton(
                    onPressed: context.read<VisitsCubit>().syncPending,
                    tooltip: 'Retry syncing',
                    icon: const Icon(Icons.sync_rounded, color: _purple))
              ]),
              if (state.visits.isEmpty)
                const _EmptyVisits()
              else
                ...state.visits.map((visit) => _VisitTile(visit: visit)),
            ]),
          ),
        ]);
      });
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state});
  final VisitsState state;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF676CEB), Color(0xFF7D79F4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                  color: _purple.withValues(alpha: .24),
                  blurRadius: 25,
                  offset: const Offset(0, 12))
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(
                child: Text('YOUR ROUTE',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5))),
            Icon(Icons.route_rounded, color: Colors.white.withValues(alpha: .8))
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${state.visits.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 39,
                    fontWeight: FontWeight.w800,
                    height: 1)),
            const SizedBox(width: 9),
            const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text('stops made today',
                    style: TextStyle(color: Colors.white70, fontSize: 13))),
            const Spacer(),
            _SyncPill(count: state.queuedCount)
          ]),
          const SizedBox(height: 17),
          ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                  value: state.visits.isEmpty
                      ? 0
                      : state.syncedCount / state.visits.length,
                  minHeight: 5,
                  backgroundColor: Colors.white.withValues(alpha: .25),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.white))),
          const SizedBox(height: 8),
          Text('${state.syncedCount} synced  ·  ${state.queuedCount} waiting',
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ]),
      );
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .17),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: .22))),
      child: Row(children: [
        Icon(count == 0 ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded,
            size: 15, color: Colors.white),
        const SizedBox(width: 5),
        Text(count == 0 ? 'All synced' : 'Syncing',
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))
      ]));
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.visit});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final synced = visit.syncStatus == SyncStatus.synced;
    final failed = visit.syncStatus == SyncStatus.failed;
    final color = synced
        ? const Color(0xFF269D78)
        : failed
            ? const Color(0xFFD47A36)
            : _purple;
    final outcome = switch (visit.outcome) {
      VisitOutcome.sale => 'Order placed',
      VisitOutcome.followUp => 'Follow up',
      VisitOutcome.noOrder => 'No order'
    };
    final time = TimeOfDay.fromDateTime(visit.visitedAt).format(context);
    return Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .78),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .95)),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF414B77).withValues(alpha: .035),
                  blurRadius: 14,
                  offset: const Offset(0, 5))
            ]),
        child: Row(children: [
          Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(
                  visit.outcome == VisitOutcome.sale
                      ? Icons.shopping_bag_outlined
                      : visit.outcome == VisitOutcome.followUp
                          ? Icons.schedule_rounded
                          : Icons.storefront_outlined,
                  color: color)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(visit.shopName,
                    style: const TextStyle(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('$outcome  ·  $time',
                    style: const TextStyle(color: _muted, fontSize: 11)),
                if (visit.note.isNotEmpty)
                  Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(visit.note,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, fontSize: 11)))
              ])),
          const SizedBox(width: 8),
          Icon(
              synced
                  ? Icons.check_circle_rounded
                  : failed
                      ? Icons.sync_problem_rounded
                      : Icons.schedule_rounded,
              size: 18,
              color: color)
        ]));
  }
}

class _EmptyVisits extends StatelessWidget {
  const _EmptyVisits();
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .52),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white, width: 1.4)),
      child: Column(children: [
        Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
                color: Color(0xFFE9EBFF), shape: BoxShape.circle),
            child: const Icon(Icons.storefront_rounded, color: _purple)),
        const SizedBox(height: 12),
        const Text('Your first stop starts here',
            style: TextStyle(color: _ink, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('Log a visit and it’ll be saved right on your phone.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12))
      ]));
}

class _OverviewView extends StatelessWidget {
  const _OverviewView();
  @override
  Widget build(BuildContext context) => BlocBuilder<VisitsCubit, VisitsState>(
      builder: (context, state) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 110),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('A little overview',
                style: TextStyle(
                    color: _ink, fontWeight: FontWeight.w800, fontSize: 30)),
            const SizedBox(height: 8),
            const Text('Your field activity for today.',
                style: TextStyle(color: _muted, fontSize: 15)),
            const SizedBox(height: 24),
            _SummaryCard(state: state),
            const SizedBox(height: 18),
            _Metric(
                label: 'Visits logged',
                value: '${state.visits.length}',
                icon: Icons.storefront_outlined,
                color: _purple),
            _Metric(
                label: 'Successfully synced',
                value: '${state.syncedCount}',
                icon: Icons.cloud_done_outlined,
                color: const Color(0xFF269D78)),
            _Metric(
                label: 'Waiting for signal',
                value: '${state.queuedCount}',
                icon: Icons.cloud_upload_outlined,
                color: const Color(0xFFE49A43))
          ])));
}

class _Metric extends StatelessWidget {
  const _Metric(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white)),
      child: Row(children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style:
                    const TextStyle(color: _ink, fontWeight: FontWeight.w600))),
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w800, fontSize: 19))
      ]));
}

String _weekday(int value) =>
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][value - 1];
String _month(int value) => [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][value - 1];
