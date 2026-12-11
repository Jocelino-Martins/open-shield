import 'models/alert_config.dart';import 'services/open_shield_service.dart';
void main() {  final config = AlertConfig(    triggerPhrase: 'ajuda agora',    acousticThresholdDb: 85.0,    bluetoothRssiLimit: -80,    emergencyContacts: ['+351000000000'],  );
  final shieldService = OpenShieldService(config);
  shieldService.stateStream.listen((state) {    print('Estado atual do Open-Shield: $state');  });
  shieldService.arm();}
