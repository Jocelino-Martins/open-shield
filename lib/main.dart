// SPDX-License-Identifier: GPL-3.0-or-later
// Open-Shield (by Jocelino Martins) - GNU GPLv3

import 'package:flutter/material.dart';

void main() {
  runApp(const OpenShieldApp());
}

class OpenShieldApp extends StatelessWidget {
  const OpenShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Open-Shield',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const OpenShieldHomePage(),
    );
  }
}

enum ShieldProtocol {
  protocol1Callback('Protocolo 1', 'SMS a 3 contactos a pedir chamada de retorno'),
  protocol2Police('Protocolo 2', 'SMS a 3 contactos a pedir polícia + geolocalização'),
  protocol3PoliceEscalada('Protocolo 3', 'Escalada: SMS a 3 contactos a pedir polícia + geolocalização');

  const ShieldProtocol(this.title, this.summary);
  final String title;
  final String summary;
}

class OpenShieldHomePage extends StatefulWidget {
  const OpenShieldHomePage({super.key});

  @override
  State<OpenShieldHomePage> createState() => _OpenShieldHomePageState();
}

class _OpenShieldHomePageState extends State<OpenShieldHomePage> {
  final TextEditingController _secretPhraseController =
      TextEditingController(text: 'Já vi a minha irmã');
  final TextEditingController _deactivationInputController = TextEditingController();

  final List<String> _emergencyContacts = [
    '+351 910 000 001',
    '+351 910 000 002',
    '+351 910 000 003',
  ];

  bool _alarmArmed = false;
  double _bleRadiusMeters = 2.5; // Faixa alvo: 2 a 3 metros
  bool _bleTagInRange = true;
  ShieldProtocol _activeProtocol = ShieldProtocol.protocol1Callback;
  final List<String> _eventLog = [];

  @override
  void dispose() {
    _secretPhraseController.dispose();
    _deactivationInputController.dispose();
    super.dispose();
  }

  void _logEvent(String entry) {
    final now = TimeOfDay.now().format(context);
    setState(() {
      _eventLog.insert(0, '[$now] $entry');
    });
  }

  void _triggerProtocol(ShieldProtocol protocol, {required String reason}) {
    setState(() {
      _activeProtocol = protocol;
      _alarmArmed = true;
    });

    final recipients = _emergencyContacts.join(', ');
    if (protocol == ShieldProtocol.protocol1Callback) {
      _logEvent(
        'ALERTA P1 ($reason): SMS enviado para [$recipients] a pedir CHAMADA DE RETORNO.',
      );
    } else {
      _logEvent(
        'ALERTA ${protocol.title.toUpperCase()} ($reason): SMS enviado para [$recipients] a pedir POLÍCIA com geolocalização (38.09, -7.86).',
      );
    }
  }

  void _toggleBleProximity(bool inRange) {
    setState(() {
      _bleTagInRange = inRange;
    });
    if (!inRange) {
      _triggerProtocol(
        ShieldProtocol.protocol2Police,
        reason: 'Bluetooth fora do raio de ${_bleRadiusMeters.toStringAsFixed(1)} m',
      );
    } else {
      _logEvent('Etiqueta Bluetooth dentro do raio de segurança.');
    }
  }

  void _attemptSecretDeactivation() {
    final expected = _secretPhraseController.text.trim().toLowerCase();
    final provided = _deactivationInputController.text.trim().toLowerCase();

    if (expected.isNotEmpty && provided == expected) {
      setState(() {
        _alarmArmed = false;
      });
      _deactivationInputController.clear();
      _logEvent('Desativação secreta confirmada por frase de segurança.');
    } else {
      _logEvent('Falha na desativação: frase secreta não corresponde.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Open-Shield'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: _alarmArmed ? Colors.red.shade50 : Colors.teal.shade50,
            child: ListTile(
              leading: Icon(
                _alarmArmed ? Icons.notifications_active : Icons.shield,
                color: _alarmArmed ? Colors.red : Colors.teal,
                size: 32,
              ),
              title: Text(
                _alarmArmed ? 'ESCUDO ATIVO / ALARME' : 'ESCUDO EM ESPERA',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${_activeProtocol.title}: ${_activeProtocol.summary}'),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Proximidade Bluetooth (Anti-Furto: 2–3 m)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _bleRadiusMeters,
                    min: 2.0,
                    max: 3.0,
                    divisions: 10,
                    label: '${_bleRadiusMeters.toStringAsFixed(1)} m',
                    onChanged: (value) => setState(() => _bleRadiusMeters = value),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _bleTagInRange
                            ? 'Dispositivo emparelhado: DENTRO do raio'
                            : 'Dispositivo emparelhado: FORA do raio',
                      ),
                      Switch(
                        value: _bleTagInRange,
                        onChanged: _toggleBleProximity,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _triggerProtocol(
                  ShieldProtocol.protocol1Callback,
                  reason: 'Ativação por voz / manual',
                ),
                icon: const Icon(Icons.phone_callback),
                label: const Text('Protocolo 1 (Chamada)'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _triggerProtocol(
                  ShieldProtocol.protocol2Police,
                  reason: 'Escalada manual P2',
                ),
                icon: const Icon(Icons.local_police),
                label: const Text('Protocolo 2 (Polícia)'),
              ),
              OutlinedButton.icon(
                onPressed: () => _triggerProtocol(
                  ShieldProtocol.protocol3PoliceEscalada,
                  reason: 'Escalada crítica P3',
                ),
                icon: const Icon(Icons.warning_amber),
                label: const Text('Protocolo 3 (Crítico)'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frase Secreta de Desativação',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _secretPhraseController,
                    decoration: const InputDecoration(
                      labelText: 'Frase configurada',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _deactivationInputController,
                          decoration: const InputDecoration(
                            labelText: 'Testar frase para desarmar',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _attemptSecretDeactivation,
                        child: const Text('Desarmar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Registo de Eventos (3 Contactos Configurados)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          if (_eventLog.isEmpty)
            const Text('Sem eventos registados nesta sessão.')
          else
            ..._eventLog.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(item, style: const TextStyle(fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }
}
