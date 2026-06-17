# 02 — Conceitos de Segurança

> Entenda os fundamentos antes de colocar a mão na massa.

---

## 🔵 Blue Team vs 🔴 Red Team

| | Red Team | Blue Team |
|---|---|---|
| **Papel** | Atacante | Defensor |
| **Objetivo** | Encontrar vulnerabilidades | Detectar e responder a ataques |
| **Ferramentas** | Kali, Metasploit, Hydra, Nmap | Wazuh, Splunk, Wireshark |
| **Mentalidade** | "Como eu invado?" | "Como eu detecto e bloqueio?" |

Neste lab você pratica os **dois lados**: usa o Kali para atacar e o Wazuh para defender.

---

## 🏢 O que é um SOC?

**SOC (Security Operations Center)** é o time/ambiente responsável por monitorar, detectar e responder a incidentes de segurança em tempo real.

```
         LOGS DE TODA A INFRAESTRUTURA
                      │
                      ▼
              ┌───────────────┐
              │   SIEM/Wazuh  │  ← coleta, analisa e correlaciona
              └───────────────┘
                      │
                      ▼
              ┌───────────────┐
              │  Analista SOC │  ← investiga e responde
              └───────────────┘
```

---

## 📊 O que é SIEM?

**SIEM (Security Information and Event Management)** é uma plataforma que:

1. **Coleta** logs de todas as fontes (servidores, firewalls, aplicações)
2. **Correlaciona** eventos — ex: 8 falhas de login seguidas = brute force
3. **Alerta** quando detecta padrões suspeitos
4. **Armazena** histórico para investigação forense

O **Wazuh** é um SIEM open source que faz tudo isso gratuitamente.

---

## 🛡️ O que é XDR?

**XDR (Extended Detection and Response)** vai além do SIEM — além de detectar, ele **responde automaticamente** ao ataque.

No nosso lab o Wazuh age como XDR quando bloqueia automaticamente o IP do atacante via **Active Response**.

---

## 🗺️ MITRE ATT&CK

Framework que mapeia as táticas e técnicas usadas por atacantes reais.

| Tática | O que é | Exemplo no lab |
|--------|---------|----------------|
| **Reconnaissance** | Reconhecimento | Nmap scan |
| **Initial Access** | Primeiro acesso | Brute force SSH |
| **Defense Evasion** | Evasão de defesas | Processos normais do Windows |
| **Privilege Escalation** | Escalada de privilégio | Conta admin |
| **Persistence** | Manter acesso | Serviços no startup |

O dashboard do Wazuh mapeia automaticamente cada alerta para o MITRE ATT&CK.

---

## 🔑 Conceitos de Rede

### IP Privado vs Público

| Tipo | Faixa | Visível na internet? |
|------|-------|----------------------|
| **Privado** | 192.168.x.x / 10.x.x.x | ❌ Não |
| **Público** | Qualquer outro | ✅ Sim |

### NAT (Network Address Translation)
Seu roteador faz a tradução entre o IP público (visível na internet) e os IPs privados da sua rede doméstica. Por isso dispositivos atrás do roteador não são acessíveis diretamente da internet.

### Portas
Cada serviço "escuta" em uma porta específica:

| Porta | Serviço |
|-------|---------|
| 22 | SSH |
| 80 | HTTP |
| 443 | HTTPS |
| 1514 | Wazuh agente |
| 3389 | RDP |

---

## 🔐 SSH (Secure Shell)

Protocolo para acessar e controlar máquinas remotamente via terminal, de forma criptografada.

```
Máquina A                    Máquina B
   │                              │
   │  ssh usuario@192.168.0.102   │
   │─────────────────────────────►│
   │                              │
   │ ◄── terminal da Máquina B ── │
```

### Brute Force SSH
Ataque que tenta adivinhar a senha testando combinações automaticamente. O Hydra com o rockyou.txt (14 milhões de senhas) faz isso em alta velocidade.

---

## 📋 Glossário

| Termo | Significado |
|-------|-------------|
| **CVE** | Common Vulnerabilities and Exposures — identificador de vulnerabilidades |
| **IOC** | Indicator of Compromise — evidência de que algo foi comprometido |
| **FIM** | File Integrity Monitoring — monitora mudanças em arquivos |
| **SCA** | Security Configuration Assessment — avalia configurações de segurança |
| **Active Response** | Ação automática do Wazuh em resposta a um alerta |
| **Decoder** | Componente do Wazuh que interpreta o formato dos logs |
| **Rule** | Regra que define quando gerar um alerta |
| **Agent** | Software instalado nos endpoints que envia logs ao servidor |
| **Indexer** | Componente que armazena e indexa os alertas |
| **Wordlist** | Lista de senhas usada em ataques de brute force |
