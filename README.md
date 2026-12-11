# Open-Shield
Sistema autónomo e aberto de proteção cívica, alerta de emergência por voz/sensores acústicos e segurança anti-roubo por proximidade Bluetooth.
## Princípios- **Código Aberto (GNU GPLv3):** Livre para auditoria, uso e melhoria comunitária.- **Autonomia:** Funcionamento local sem dependência de servidores centrais para deteção crítica.- **Simplicidade Modular:** Arquitetura leve desenhada para resposta rápida em dispositivos móveis.
## Estrutura do Projeto- `src/main.dart` — Ponto de entrada da aplicação e interface principal.- `src/services/open_shield_service.dart` — Motor de monitorização acústica, voz e proximidade Bluetooth.- `src/models/alert_config.dart` — Configuração de limiares e contactos de emergência.
# Image-Lock
Utilitário local, leve e sem dependências externas para assinatura criptográfica (ECDSA) e verificação de integridade de imagens digitais no momento da captura.
## ObjetivoDetetar qualquer alteração, edição ou adulteração posterior à captura original, garantindo prova matemática da autenticidade dos metadados e dos píxeis.
## Estrutura do Projeto- `src/signer.py` — Geração de hash SHA-256 e assinatura digital ECDSA da imagem.- `src/verifier.py` — Verificação offline da assinatura e deteção de adulteração.- `src/cli.py` — Interface simples de linha de comandos para assinar e verificar ficheiros
