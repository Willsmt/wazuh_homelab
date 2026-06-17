# 05 — Instalação do Agente Wazuh no Windows

> Instalação e configuração do agente Wazuh no Windows 11 para monitoramento remoto.

---

## 📋 Pré-requisitos

- Windows 10/11 (64-bit)
- PowerShell como Administrador
- Conectividade com o servidor Wazuh (`192.168.0.103`)

---

## 🚀 Instalação via Dashboard (recomendado)

### Passo 1 — Acessar o assistente no Dashboard

No browser, acesse `https://192.168.0.103` e vá em:
```
Agents Management > Summary > Deploy new agent
```

### Passo 2 — Preencher as informações

- **Sistema operacional:** Windows
- **IP do servidor:** `192.168.0.103`
- **Nome do agente:** `windows-alvo`

### Passo 3 — Copiar o comando gerado

O dashboard gera um comando pronto. Exemplo:
```powershell
Invoke-WebRequest -Uri https://packages.wazuh.com/4.x/windows/wazuh-agent-4.12.0-1.msi -OutFile $env:tmp\wazuh-agent; msiexec.exe /i $env:tmp\wazuh-agent /q WAZUH_MANAGER='192.168.0.103' WAZUH_AGENT_NAME='windows-alvo'
```

### Passo 4 — Executar no PowerShell como Administrador

Cole e execute o comando gerado.

### Passo 5 — Iniciar o serviço
```powershell
NET START WazuhSvc
```

### Passo 6 — Verificar status
```powershell
Get-Service WazuhSvc
# Deve mostrar Status: Running
```

---

## ✅ Verificar no Dashboard

Acesse:
```
Agents Management > Summary
```

O agente `windows-alvo` deve aparecer com status **Active** e IP `192.168.0.102`.

---

## 📁 Estrutura de Diretórios do Agente

```
C:\Program Files (x86)\ossec-agent\
├── ossec.conf              ← configuração do agente
├── ossec.log               ← log do agente
└── active-response\
    ├── active-responses.log    ← log do active response
    └── bin\                    ← scripts de resposta
```

---

## 🔄 Comandos de Manutenção (PowerShell)

```powershell
# Ver status do agente
Get-Service WazuhSvc

# Iniciar/parar/reiniciar
Start-Service WazuhSvc
Stop-Service WazuhSvc
Restart-Service WazuhSvc

# Ver log do agente (últimas 30 linhas)
Get-Content "C:\Program Files (x86)\ossec-agent\ossec.log" | Select-Object -Last 30

# Ver log do active-response
Get-Content "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"
```

---

## ⚙️ Configuração Manual do ossec.conf

Para adicionar monitoramento do log SSH do OpenSSH:

```powershell
Add-Content "C:\Program Files (x86)\ossec-agent\ossec.conf" @"
<ossec_config>
  <localfile>
    <log_format>syslog</log_format>
    <location>C:\ProgramData\ssh\logs\sshd.log</location>
  </localfile>
</ossec_config>
"@

Restart-Service WazuhSvc
```

---

## ❌ Desinstalar

```powershell
# Via PowerShell como Administrador
Get-Package "Wazuh Agent" | Uninstall-Package
```

Ou via **Painel de Controle > Programas > Desinstalar um programa**.
