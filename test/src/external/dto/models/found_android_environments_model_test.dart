import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/found_android_environments_entity.dart';
import 'package:linux_gaming/src/external/dto/models/found_android_environments_model.dart';

void main() {
  test(
    'given an emulator saved with its device name when read back then the device name is kept',
    () {
      const foundEnvironments = FoundAndroidEnvironmentsEntity(
        hasAndroidSdk: true,
        isWaydroidInstalled: false,
        emulatorSetupCommands: [],
        waydroidSetupCommands: [],
        environments: [
          AndroidEnvironmentEntity(
            id: 'emulator:Pixel_6',
            name: 'Pixel 6',
            kind: AndroidEnvironmentKindEnum.emulator,
            abis: ['x86_64'],
            hasPlayStore: false,
            emulatorDeviceName: 'Pixel_6',
          ),
        ],
      );

      final readBack = FoundAndroidEnvironmentsModel.fromJsonText(
        const FoundAndroidEnvironmentsModel(foundEnvironments).toJsonText(),
      );

      expect(readBack.environments.single.emulatorDeviceName, 'Pixel_6');
    },
  );

  test(
    'given an emulator saved before device names were saved when read then its name comes from its id',
    () {
      final readBack = FoundAndroidEnvironmentsModel.fromJsonText(
        '{"environments": [{"id": "emulator:Pixel_6", "name": "Pixel 6", '
        '"kind": "emulator", "abis": []}]}',
      );

      expect(readBack.environments.single.emulatorDeviceName, 'Pixel_6');
    },
  );
}
