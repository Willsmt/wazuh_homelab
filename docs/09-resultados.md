# 09 — Resultados e Análise

> O que o Wazuh detectou antes, durante e depois dos ataques.

---

## 📊 Resultado Geral do Lab

| Métrica | Valor |
|---------|-------|
| Total de eventos capturados | 32.540+ |
| Tentativas de brute force | 21.555 |
| Logins com sucesso | 17 |
| Alertas level 10+ | 5+ |
| Tempo para detecção | < 2 minutos |

---

## 🔍 Estado inicial — Sem ataque

Assim que o agente conectou ao servidor, o Wazuh já detectou problemas **antes de qualquer ataque**:

### Vulnerability Detection
| Severidade | Quantidade | Principal causa |
|------------|------------|-----------------|
| Critical | 0 | — |
| High | 6 | Steam desatualizado |
| Medium | 3 | Python 3.12.7 |
| Low | 0 | — |

### SCA Score: 23%
O benchmark **CIS Windows 11 Enterprise** avaliou 482 controles:
- ✅ **112 passaram**
- ❌ **361 falharam**
- ⚪ **9 não aplicáveis**

> **Contexto:** 23% é comum em máquinas domésticas. O CIS Benchmark foi criado para ambientes corporativos com políticas rígidas. Não significa que a máquina está em perigo para uso doméstico.

### MITRE ATT&CK (estado normal)
| Tática | Ocorrências | Causa provável |
|--------|-------------|----------------|
| Defense Evasion | 10 | Processos normais do Windows |
| Privilege Escalation | 9 | Conta admin em uso |
| Initial Access | 7 | Logons normais do sistema |
| Persistence | 7 | Serviços no startup |

---

## 💣 Durante o ataque (Hydra Brute Force)

### Evolução dos eventos

```
Antes do ataque:     530 eventos totais
Durante o ataque:  32.540 eventos (+6.000%)
                         │
                         └─► pico de 80.000 eventos/30min no gráfico
```

### Top 5 alertas gerados
1. **Logon Failure** — 21.555 ocorrências
2. **Non service account logged off**
3. **Service logon event from non standard account**
4. **Special privileges assigned to new logon**
5. **Windows Logon Success** (processo SSH interno)

### Regras disparadas
| Rule ID | Level | Descrição | Ocorrências |
|---------|-------|-----------|-------------|
| 60122 | 5 | Logon Failure - Unknown user or bad password | 21.555+ |
| 100001 | 5 | Windows OpenSSH: Failed password attempt | 21.555+ |
| 100002 | 10 | Windows OpenSSH: Brute force attack detected | 5+ |

---

## 📋 Análise dos Logs

### Log do Windows Security (EventID 4625)
```json
{
  "win": {
    "system": {
      "eventID": "4625",
      "severityValue": "AUDIT_FAILURE",
      "computer": "wills"
    },
    "eventdata": {
      "targetUserName": "NOUSER",
      "targetDomainName": "wills",
      "failureReason": "Nome de usuário desconhecido ou senha incorreta",
      "logonType": "8",
      "processName": "C:\\Windows\\System32\\OpenSSH\\sshd.exe"
    }
  }
}
```

**Problema:** o campo `ipAddress` não é preenchido pelo OpenSSH no Windows — por isso precisamos do sshd.log.

### Log do OpenSSH (sshd.log)
```
4312 2026-06-17 01:41:27.520 Failed password for invalid user wills from 192.168.0.106 port 60926 ssh2
```

**Vantagem:** contém o IP do atacante (`192.168.0.106`).

---

## 🛡️ Active Response em Ação

O script `block-attacker.sh` foi executado e bloqueou o IP:

```
2026/06/17 03:10:42 Blocking IP: 192.168.0.106
2026/06/17 03:10:42 IP 192.168.0.106 blocked successfully
```

Verificação no UFW:
```
Anywhere    DENY    192.168.0.106
```

---

## 📈 Lições Aprendidas

### 1. O Wazuh captura tudo
Mesmo sem configuração extra, o agente Windows já monitora o Security Log e detectou 21.555 tentativas automaticamente.

### 2. OpenSSH no Windows tem limitações
O EventID 4625 não inclui o IP do atacante — foi necessário criar um decoder customizado para o sshd.log.

### 3. Decoders e regras customizados são poderosos
Com poucas linhas de XML criamos:
- Um decoder que extrai user e IP do log
- Uma regra base (100001) para cada tentativa
- Uma regra de correlação (100002) que detecta o padrão de ataque

### 4. O ataque é rápido, a detecção é mais rápida
O Hydra disparou 21.555 tentativas em poucos minutos. O Wazuh detectou o padrão em menos de 2 minutos e disparou o alerta de brute force.

### 5. Segurança em camadas
- **Prevenção:** senha forte
- **Detecção:** Wazuh + regras customizadas
- **Resposta:** UFW bloqueia o IP automaticamente

---

## 🎯 Próximos Passos

- [ ] Configurar notificações por email quando nível 10+ disparar
- [ ] Adicionar monitoramento de FIM (File Integrity Monitoring)
- [ ] Simular outros ataques: SQL injection, XSS, escalada de privilégio
- [ ] Configurar integração com Slack para alertas em tempo real
- [ ] Adicionar segundo agente Linux para monitorar o Ubuntu também
- [ ] Explorar o MITRE ATT&CK mapping no dashboard
