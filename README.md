# 🛡️ Wazuh Home Lab — Blue Team na Prática

> Lab completo de segurança defensiva com Wazuh SIEM, simulação de ataques com Kali Linux e detecção em tempo real.

![Blue Team](https://img.shields.io/badge/Blue%20Team-Defensive%20Security-blue)
![Wazuh](https://img.shields.io/badge/Wazuh-4.12-red)
![Kali Linux](https://img.shields.io/badge/Kali-Linux-557C94)
![Windows](https://img.shields.io/badge/Windows-11-0078D6)

---

## 🎯 Objetivo

Montar um ambiente real de monitoramento de segurança em casa, simulando um ataque de brute force SSH com Kali Linux e detectando/bloqueando automaticamente com o Wazuh SIEM.

---

## 🖥️ Arquitetura do Lab

```
┌─────────────────────┐         ┌─────────────────────┐         ┌─────────────────────┐
│   UBUNTU            │◄────────│   WINDOWS 11 (alvo) │◄────────│   KALI LINUX (VM)   │
│   192.168.0.103     │ agente  │   192.168.0.102      │  ataque │   192.168.0.106     │
│                     │         │                      │         │                     │
│   Wazuh Server      │         │   Wazuh Agent        │         │   Hydra             │
│   Wazuh Dashboard   │         │   OpenSSH Server     │         │   Nmap              │
│   Wazuh Indexer     │         │                      │         │   Rockyou.txt       │
└─────────────────────┘         └─────────────────────┘         └─────────────────────┘
         porta 443                    porta 1514/TCP
```

---

## 📚 Documentação

| # | Arquivo | Conteúdo |
|---|---------|----------|
| 01 | [Arquitetura](docs/01-arquitetura.md) | Diagrama e explicação do lab |
| 02 | [Conceitos](docs/02-conceitos.md) | Blue Team, SIEM, SOC, MITRE ATT&CK |
| 03 | [Comandos Linux](docs/03-linux-commands.md) | Referência completa de comandos |
| 04 | [Instalação Wazuh](docs/04-instalacao-wazuh.md) | Servidor no Ubuntu |
| 05 | [Agente Windows](docs/05-agente-windows.md) | Instalação e configuração |
| 06 | [SSH Remoto](docs/06-ssh-remoto.md) | Acesso remoto nos dois sentidos |
| 07 | [Ataques com Kali](docs/07-ataques-kali.md) | Nmap, Hydra, reconhecimento |
| 08 | [Active Response](docs/08-active-response.md) | Decoder, regras e bloqueio automático |
| 09 | [Resultados](docs/09-resultados.md) | Análise dos alertas e prints |

---

## ⚡ Resultados

- **21.555 tentativas** de brute force detectadas em minutos
- **Decoder customizado** para OpenSSH no Windows
- **Regras personalizadas** 100001 e 100002 criadas do zero
- **Bloqueio automático** do IP atacante via UFW

---

## 🛠️ Stack

- **Wazuh 4.12** — SIEM + XDR
- **Ubuntu 24.04** — Servidor
- **Windows 11** — Alvo monitorado
- **Kali Linux** — Simulação de ataques
- **Hydra** — Brute force SSH
- **Nmap** — Reconhecimento de rede

---

## 👨‍💻 Autor

**Willians** — Dev com visão de segurança  
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue)](https://www.linkedin.com/in/willians-martins-dev/)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-black)](https://github.com/Willsmt)

---

> ⚠️ **Aviso:** Este lab é para fins educacionais. Todos os ataques foram realizados em ambiente controlado e isolado, contra máquinas próprias.
