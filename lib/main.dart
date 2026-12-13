import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/order_bloc.dart';
import 'repository/mock_repository.dart';
import 'screens/flow_screen.dart';

void main() {
  final repository = MockRepository();
  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final MockRepository repository;
  const MyApp({required this.repository, super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (_) => OrderBloc(repository: repository)..add(LoadRestaurants()),
        child: MaterialApp(
          title: 'Food Order App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorSchemeSeed: Colors.deepOrange,
            useMaterial3: true,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          // Keep the phone-sized layout centred on wide (web / desktop) screens.
          builder: (context, child) => ColoredBox(
            color: const Color(0xFFEFE7E4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Material(elevation: 2, child: child),
              ),
            ),
          ),
          home: const FlowScreen(),
        ),
      ),
    );
  }
}
