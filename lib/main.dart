import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/state/bloc/bloc_mapper_adapter.dart';
import 'presentation/state/bloc/mapper_bloc.dart';

void main() {
  runApp(const PadBindApp());
}

class PadBindApp extends StatelessWidget {
  const PadBindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadBind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blueAccent,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (_) => MapperBloc(),
        child: const BlocMapperAdapter(),
      ),
    );
  }
}