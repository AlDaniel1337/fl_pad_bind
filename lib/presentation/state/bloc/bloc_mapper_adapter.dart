import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pad_bind/presentation/pages/profiles_page.dart';
import '../../contracts/mapper_view_model.dart';
import '../../pages/home_page/home_page.dart';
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
      onToggleQuickSwitch: (enabled) => bloc.add(QuickSwitchToggled(enabled)),
      onChangeQuickSwitchModifier: (key) => bloc.add(QuickSwitchModifierChanged(key)),
      onChangeProfileQuickKey: (key) => bloc.add(ProfileQuickKeyChanged(bloc.activeProfileId, key)),
      onRefreshControllers: () => bloc.add(const ControllersRefreshRequested()),
      onSelectController: (index) => bloc.add(ControllerSelected(index)),
      onTogglePrecisionMode: (v) => bloc.add(PrecisionModeToggled(v)),
      onChangePrecisionTriggerKey: (k) => bloc.add(PrecisionTriggerKeyChanged(k)),
      onChangePrecisionSensitivity: (v) => bloc.add(PrecisionSensitivityChanged(v)),
      onStartButtonBind: (buttonCode) => bloc.add(ButtonBindStarted(buttonCode)),
      onSequencesChanged: (sequences) => bloc.add(SequencesUpdated(sequences)),
      onEntryTriggerChanged: (profileId, trigger) => bloc.add(
        ProfileEntryTriggerChanged(profileId: profileId, trigger: trigger),
      ),
      onOpenProfiles: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: bloc, // Pasa la instancia existente a la nueva ruta
              child: BlocBuilder<MapperBloc, MapperBlocState>(
                builder: (ctx, _) => ProfilesPage(
                  profiles: bloc.profiles,
                  activeProfileId: bloc.activeProfileId,
                  onSelectProfile: (p) => bloc.add(ProfileSelected(p)),
                  onCreateProfile: (name) => bloc.add(ProfileCreated(name)),
                  onDeleteProfile: (p) => bloc.add(ProfileDeleted(p)),
                  onImportProfile: (path) => bloc.add(ProfileImported(path)),
                  onExportBundle: (selected, dest) => bloc.add(ProfilesBundleExported(selected, dest)),
                  onDuplicateProfile: (p, newName) => bloc.add(ProfileDuplicated(p, newName)),
                  onChangeProfileQuickKey: (p, key) => bloc.add(ProfileQuickKeyChanged(p.id, key)),
                  onRenameProfile: (p, newName) => bloc.add(ProfileRenamed(p.id, newName)),
                ),
              ),
            ),
          ),
        );
      },
      onSaveProfile: () => bloc.add(const ProfileSaved()),
      onStartQuickBind: () => bloc.add(const QuickBindStarted()),
      onCancelBind: () => bloc.add(const BindCancelled()),
      onEditBinding: (keyOrId) => bloc.add(KeyCaptured(keyOrId)),
      onDeleteBinding: (id) => bloc.add(BindingDeleted(id)),
      onKeyCaptured: (keyLabel) => bloc.add(KeyCaptured(keyLabel)),
      onChangeRightStickMode: (mode) => bloc.add(RightStickModeChanged(mode)),
      onChangeMouseSensitivity: (v) => bloc.add(MouseSensitivityChanged(v)),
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