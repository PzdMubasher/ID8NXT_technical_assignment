import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/datasources/visit_database.dart';
import 'data/repositories/visit_repository_impl.dart';
import 'data/services/sync_service.dart';
import 'domain/repositories/visit_repository.dart';
import 'presentation/cubit/visits_cubit.dart';
import 'presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database =
      await $FloorVisitDatabase.databaseBuilder('field_notes.db').build();
  final VisitRepository repository = VisitRepositoryImpl(database.visitDao);

  runApp(FieldNotesApp(repository: repository));
}

class FieldNotesApp extends StatelessWidget {
  const FieldNotesApp({super.key, required this.repository});

  final VisitRepository repository;

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
        value: repository,
        child: BlocProvider(
          create: (_) =>
              VisitsCubit(repository, const SyncService())..watchToday(),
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
