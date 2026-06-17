# 01 — Arquitetura do Lab

> Visão completa do ambiente montado para o lab de segurança.

---

## 🖥️ Máquinas

| Máquina | OS | IP | Função |
|---------|----|----|--------|
| PC Principal | Ubuntu 24.04 | `192.168.0.103` | Wazuh Server + Dashboard |
| PC Secundário | Windows 11 | `192.168.0.102` | Alvo monitorado |
| VM | Kali Linux | `192.168.0.106` | Atacante |

Todas na mesma rede doméstica `192.168.0.0/24` conectadas ao roteador `192.168.0.1`.

---

## 🗺️ Diagrama Completo

```
                    INTERNET
                        │
                        │ IP Público (dinâmico)
                        ▼
              ┌─────────────────┐
              │    ROTEADOR     │
              │  192.168.0.1    │
              └────────┬────────┘
                       │ Rede Local 192.168.0.0/24
          ┌────────────┼────────────┐
          │            │            │
          ▼            ▼            ▼
   ┌────────────┐ ┌────────────┐ ┌────────────┐
   │   UBUNTU   │ │  WINDOWS   │ │    KALI    │
   │.0.103      │ │.0.102      │ │.0.106      │
   │            │ │            │ │            │
   │ Wazuh      │◄│ Wazuh      │◄│ Hydra      │
   │ Server     │ │ Agent      │ │ Nmap       │
   │ Dashboard  │ │ OpenSSH    │ │ Rockyou    │
   │ Indexer    │ │ sshd.log   │ │            │
   └────────────┘ └────────────┘ └────────────┘
        │                │              │
        │◄───── porta 1514/TCP ─────────┘(agente→servidor)
        │                               │
        │◄═══════════════════════════════(ataque SSH)
        │
   porta 443 → Dashboard (browser)
```

---

## 🔄 Fluxo de Dados

```
1. Kali ataca Windows via SSH (porta 22)
        │
2. Windows registra falhas no sshd.log
        │
3. Wazuh Agent lê o sshd.log
        │
4. Agent envia eventos para o Server (porta 1514)
        │
5. Server aplica decoder → extrai IP do atacante
        │
6. Server aplica regras → detecta padrão de brute force
        │
7. Active Response executa block-attacker.sh
        │
8. UFW bloqueia o IP do Kali
        │
9. Dashboard exibe alertas em tempo real (porta 443)
```

---

## 🧩 Componentes do Wazuh

### Wazuh Indexer
- Fork do OpenSearch
- Armazena todos os alertas e eventos
- Permite busca e filtragem histórica

### Wazuh Server
- Recebe eventos dos agentes
- Aplica decoders e regras
- Gera alertas
- Executa active responses

### Wazuh Dashboard
- Interface web (porta 443)
- Visualização de alertas
- MITRE ATT&CK mapping
- Vulnerability Detection
- Security Configuration Assessment

### Wazuh Agent
- Instalado no endpoint (Windows/Linux/Mac)
- Coleta logs locais
- Monitora integridade de arquivos (FIM)
- Executa comandos do active response

---

## 📡 Portas utilizadas

| Porta | Protocolo | Uso |
|-------|-----------|-----|
| 22 | TCP | SSH (acesso remoto) |
| 443 | TCP | Dashboard Wazuh (HTTPS) |
| 1514 | TCP | Comunicação agente → servidor |
| 1515 | TCP | Registro de novos agentes |
| 55000 | TCP | API REST do Wazuh |

---

## 💾 Requisitos de Hardware

### Servidor Wazuh (Ubuntu)
| Recurso | Mínimo | Usado no lab |
|---------|--------|-------------|
| RAM | 4 GB | 8 GB |
| Disco | 10 GB | SSD |
| CPU | 2 cores | 6 cores |

### Agente Windows
| Recurso | Impacto |
|---------|---------|
| RAM | ~50 MB |
| CPU | < 1% |
| Disco | ~200 MB |

### VM Kali
| Recurso | Mínimo |
|---------|--------|
| RAM | 2 GB |
| Disco | 20 GB |
