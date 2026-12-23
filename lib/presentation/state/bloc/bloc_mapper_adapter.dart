import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../contracts/mapper_view_model.dart';
import '../../pages/home_page.dart';
import 'mapper_bloc.dart';
import 'mapper_event.dart';
import 'mapper_state.dart';

class BlocMapperAdapter extends StatelessWidget {
  const BlocMapperAdapter({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MapperBloc>();

    final callbacks = MapperViewCallbacks(
      onChangeViewMode: (mode) => bloc.add(ViewModeChanged(mode)),
      onToggleMapping: (enabled) => bloc.add(MappingToggled(enabled)),
      onToggleHidHide: (enabled) => bloc.add(HidHideToggled(enabled)),
      onOpenProfiles: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ventana de perfiles (siguiente paso)')),
        );
      },
      onSaveProfile: () => bloc.add(const ProfileSaved()),
      onStartQuickBind: () => bloc.add(const QuickBindStarted()),
      onCancelBind: () => bloc.add(const BindCancelled()),
      onEditBinding: (keyOrId) => bloc.add(KeyCaptured(keyOrId)),
      onDeleteBinding: (id) => bloc.add(BindingDeleted(id)),
      onKeyCaptured: (keyLabel) => bloc.add(KeyCaptured(keyLabel)),
      onChangeRightStickMode: (mode) => bloc.add(RightStickModeChanged(mode)),
    );

    return BlocBuilder<MapperBloc, MapperBlocState>(
      builder: (context, blocState) {
        return HomePage(
          state: blocState.viewState,
          callbacks: callbacks,
        );
      },
    );
  }
}