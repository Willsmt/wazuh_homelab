# 08 — Active Response: Decoder, Regras e Bloqueio Automático

> Como o Wazuh detecta e responde automaticamente ao ataque.

---

## 🧩 Como o Wazuh processa um log

```
LOG BRUTO                    DECODER                    REGRA
─────────────────────────────────────────────────────────────────
"Failed password for         Extrai:                    Se srcip
 invalid user wills           - user: wills              disparar
 from 192.168.0.106"          - srcip: 192.168.0.106     8x em 2min
                                                         → ALERTA!
```

O fluxo tem 3 fases:
1. **Pre-decoding** — identifica o formato geral do log
2. **Decoding** — extrai campos estruturados (user, IP, etc)
3. **Rule matching** — verifica se alguma regra é ativada

---

## 🔍 Problema: OpenSSH no Windows não loga o IP

O **Windows Security Log** (EventID 4625) **não inclui o IP do atacante** nos campos estruturados. Por isso precisamos ler o **log do próprio OpenSSH** (`sshd.log`), que contém o IP.

### Habilitar o log do OpenSSH no Windows

```powershell
# Criar arquivo de configuração do SSH
New-Item -Path "C:\ProgramData\ssh" -Name "sshd_config" -ItemType File -Force
Add-Content "C:\ProgramData\ssh\sshd_config" "SyslogFacility LOCAL0"
Add-Content "C:\ProgramData\ssh\sshd_config" "LogLevel DEBUG"
Restart-Service sshd
```

O log é gerado em:
```
C:\ProgramData\ssh\logs\sshd.log
```

Formato do log:
```
4312 2026-06-17 01:41:27.520 Failed password for invalid user wills from 192.168.0.106 port 60926 ssh2
```

### Configurar o agente para ler o log

Adicionar no `ossec.conf` do agente Windows:
```xml
<ossec_config>
  <localfile>
    <log_format>syslog</log_format>
    <location>C:\ProgramData\ssh\logs\sshd.log</location>
  </localfile>
</ossec_config>
```

---

## 🔧 Criar Decoder Customizado

O Wazuh não reconhece nativamente o formato do log do OpenSSH no Windows (que vem com PID na frente). Precisamos criar um decoder.

### Arquivo: `/var/ossec/etc/decoders/windows-sshd-decoder.xml`

```xml
<decoder name="windows-sshd">
  <prematch>Failed password for</prematch>
</decoder>

<decoder name="windows-sshd-failed">
  <parent>windows-sshd</parent>
  <regex>Failed password for \S+ user (\S+) from (\S+) port</regex>
  <order>user, srcip</order>
</decoder>
```

**Como funciona:**
- `<prematch>` — identifica linhas que contêm "Failed password for"
- `<regex>` — extrai o usuário e o IP usando expressão regular
- `<order>` — nomeia os campos extraídos (user e srcip)

### Testar o decoder

```bash
sudo /var/ossec/bin/wazuh-logtest
```

Cole a linha de teste:
```
4312 2026-06-17 01:41:27.520 Failed password for invalid user wills from 192.168.0.106 port 60926 ssh2
```

Resultado esperado:
```
**Phase 2: Completed decoding.
        name: 'windows-sshd'
        dstuser: 'wills'
        srcip: '192.168.0.106'
```

---

## 📏 Criar Regras Customizadas

### Arquivo: `/var/ossec/etc/rules/windows-sshd-rules.xml`

```xml
<group name="windows_sshd,authentication_failed,">

  <!-- Regra base: detecta cada tentativa de login falha -->
  <rule id="100001" level="5">
    <decoded_as>windows-sshd</decoded_as>
    <match>Failed password</match>
    <description>Windows OpenSSH: Failed password attempt</description>
    <group>authentication_failed,</group>
  </rule>

  <!-- Regra de correlação: detecta brute force (8 tentativas em 2 minutos) -->
  <rule id="100002" level="10" frequency="8" timeframe="120">
    <if_matched_sid>100001</if_matched_sid>
    <same_srcip/>
    <description>Windows OpenSSH: Brute force attack detected from $(srcip)</description>
    <group>authentication_failures,</group>
  </rule>

</group>
```

**Como funciona:**
- **100001** — dispara para cada `Failed password` detectado (level 5)
- **100002** — dispara quando a regra 100001 ocorre **8 vezes em 120 segundos** do **mesmo IP** (level 10)

### Níveis de severidade no Wazuh

| Level | Severidade | Descrição |
|-------|-----------|-----------|
| 0-3 | Info | Eventos informativos |
| 4-7 | Low/Medium | Atenção necessária |
| 8-11 | High | Ação recomendada |
| 12-15 | Critical | Ação imediata |

---

## ⚡ Active Response — Bloqueio Automático

### Script: `/var/ossec/active-response/bin/block-attacker.sh`

```bash
#!/bin/bash

LOCAL=`dirname $0`
cd $LOCAL
cd ../

# Lê o JSON enviado pelo Wazuh
read -r INPUT
SRCIP=$(echo $INPUT | grep -oP '"srcip":"\K[^"]+')

if [ -z "$SRCIP" ]; then
    echo "$(date) No IP found" >> /var/ossec/logs/active-responses.log
    exit 1
fi

echo "$(date) Blocking IP: $SRCIP" >> /var/ossec/logs/active-responses.log
sudo ufw deny from $SRCIP
echo "$(date) IP $SRCIP blocked successfully" >> /var/ossec/logs/active-responses.log
```

### Permissões do script

```bash
sudo chmod 750 /var/ossec/active-response/bin/block-attacker.sh
sudo chown root:wazuh /var/ossec/active-response/bin/block-attacker.sh
```

### Configurar no ossec.conf

```xml
<!-- Define o comando customizado -->
<command>
  <name>block-attacker</name>
  <executable>block-attacker.sh</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<!-- Configura quando executar -->
<active-response>
  <command>block-attacker</command>
  <location>local</location>
  <rules_id>100001</rules_id>
  <timeout>180</timeout>
</active-response>
```

**Parâmetros:**
| Campo | Valor | Descrição |
|-------|-------|-----------|
| `location` | `local` | Executa no servidor Wazuh |
| `rules_id` | `100001` | Dispara quando a regra 100001 ativa |
| `timeout` | `180` | Bloqueia por 3 minutos |

---

## 🔄 Fluxo completo do Active Response

```
sshd.log do Windows
        │
        │ "Failed password from 192.168.0.106"
        ▼
  Wazuh Agente
        │ envia log para o servidor
        ▼
  Wazuh Server
        │
        ├─► Decoder windows-sshd extrai srcip: 192.168.0.106
        │
        ├─► Regra 100001 dispara (level 5)
        │
        ├─► Regra 100002 dispara após 8x em 2min (level 10)
        │
        └─► Active Response executa block-attacker.sh
                │
                └─► UFW bloqueia 192.168.0.106
```

---

## 🧪 Testar manualmente

```bash
# Testar o script diretamente
echo '{"version":1,"origin":{"name":"","module":"wazuh-execd"},"command":"add","parameters":{"extra_args":[],"alert":{"data":{"srcip":"192.168.0.106"}},"program":"block-attacker.sh"}}' | sudo /var/ossec/active-response/bin/block-attacker.sh

# Verificar se o IP foi bloqueado
sudo ufw status | grep "192.168.0.106"

# Remover o bloqueio
sudo ufw delete deny from 192.168.0.106
```

---

## 📋 Checklist de configuração

```
[ ] sshd.log habilitado no Windows
[ ] Agente configurado para ler sshd.log
[ ] Decoder windows-sshd-decoder.xml criado
[ ] Regras windows-sshd-rules.xml criadas
[ ] Script block-attacker.sh criado com permissões corretas
[ ] ossec.conf configurado com command e active-response
[ ] UFW habilitado no Ubuntu
[ ] Wazuh Manager reiniciado
[ ] Agente reiniciado
[ ] Teste manual do script funcionando
```
