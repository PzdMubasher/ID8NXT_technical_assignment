import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/datasources/visit_database.dart';
import 'data/repositories/visit_repository_impl.dart';
import 'data/services/connectivity_network_status.dart';
import 'data/services/sync_service.dart';
import 'domain/repositories/visit_repository.dart';
import 'domain/repositories/visit_sync_gateway.dart';
import 'presentation/cubit/visits_cubit.dart';
import 'presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // initialize database
  final database = await VisitDatabase.getDbInstance();
  final VisitRepository repository = VisitRepositoryImpl(database.visitDao);
  final networkStatus = ConnectivityNetworkStatus();

  VisitSyncGateway syncGateway = const UnavailableVisitSyncGateway();
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    try {
      await Firebase.initializeApp();
      final firestore = FirebaseFirestore.instance;
      firestore.settings = const Settings(persistenceEnabled: true);
      syncGateway = SyncService(firestore);
    } catch (error, stackTrace) {
      debugPrint('Firebase initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  runApp(FieldNotesApp(
    repository: repository,
    syncGateway: syncGateway,
    networkStatus: networkStatus,
  ));
}

class FieldNotesApp extends StatelessWidget {
  const FieldNotesApp({
    super.key,
    required this.repository,
    required this.syncGateway,
    required this.networkStatus,
  });

  final VisitRepository repository;
  final VisitSyncGateway syncGateway;
  final ConnectivityNetworkStatus networkStatus;

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
        value: repository,
        child: BlocProvider(
          create: (_) =>
              VisitsCubit(repository, syncGateway, networkStatus)..watchToday(),
          child: MaterialApp(
            title: 'Field Notes',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              scaffoldBackgroundColor: const Color(0xFFF5F7FC),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF5664E9),
                primary: const Color(0xFF5664E9),
                surface: Colors.white,
              ),
              fontFamily: 'Roboto',
            ),
            home: const HomePage(),
          ),
        ),
      );
}
