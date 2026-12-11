import 'dart:async';import '../models/alert_config.dart';
enum ShieldState { idle, armed, alertTriggered }
class OpenShieldService {  final AlertConfig config;  ShieldState _state = ShieldState.idle;  final _stateController = StreamController<ShieldState>.broadcast();
  OpenShieldService(this.config);
  Stream<ShieldState> get stateStream => _stateController.stream;  ShieldState get currentState => _state;
  void arm() {    _state = ShieldState.armed;    _stateController.add(_state);  }
  void disarm() {    _state = ShieldState.idle;    _stateController.add(_state);  }
  void evaluateAcousticLevel(double decibels) {    if (_state == ShieldState.armed && decibels >= config.acousticThresholdDb) {      triggerEmergency('Limiar acústico excedido: ${decibels.toStringAsFixed(1)} dB');    }  }
  void evaluateVoiceCommand(String recognizedText) {    if (_state == ShieldState.armed &&        recognizedText.toLowerCase().contains(config.triggerPhrase.toLowerCase())) {      triggerEmergency('Palavra-chave de emergência detetada');    }  }
  void evaluateBluetoothProximity(int rssi) {    if (_state == ShieldState.armed && rssi < config.bluetoothRssiLimit) {      triggerEmergency('Afastamento Bluetooth detetado (RSSI: $rssi)');    }  }
  void triggerEmergency(String reason) {    if (_state == ShieldState.alertTriggered) return;    _state = ShieldState.alertTriggered;    _stateController.add(_state);    // Aqui integra o envio local de SMS/alerta e coordenadas GPS    print('[OPEN-SHIELD ALERTA] Motivo: $reason');  }
  void dispose() {    _stateController.close();  }}
