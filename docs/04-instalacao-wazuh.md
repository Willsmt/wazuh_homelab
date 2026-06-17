# 04 — Instalação do Wazuh Server (Ubuntu)

> Instalação completa do Wazuh no Ubuntu usando o installer oficial all-in-one.

---

## 📋 Pré-requisitos

### Hardware mínimo
| Recurso | Mínimo | Recomendado |
|---------|--------|-------------|
| RAM | 4 GB | 8 GB |
| Disco | 10 GB livres | 50 GB |
| CPU | 2 cores 64-bit | 4 cores |

### Verificar antes de instalar
```bash
# Checar RAM disponível
free -h

# Checar disco
df -h

# Checar conectividade com o repositório Wazuh
ping -c 3 packages.wazuh.com
```

---

## 🚀 Instalação

### Passo 1 — Atualizar o sistema
```bash
sudo apt update && sudo apt upgrade -y
```

### Passo 2 — Baixar o installer oficial
```bash
curl -sO https://packages.wazuh.com/4.12/wazuh-install.sh
```

### Passo 3 — Executar a instalação all-in-one
```bash
sudo bash ./wazuh-install.sh -a
```

> ⏱️ Leva entre 5 e 15 minutos. O script instala automaticamente:
> - **Wazuh Indexer** — armazena alertas (fork do OpenSearch)
> - **Wazuh Server** — motor de regras e análise
> - **Wazuh Dashboard** — interface web na porta 443

### Passo 4 — Salvar as credenciais ⚠️
Ao final da instalação aparece no terminal:
```
User: admin
Password: <senha gerada automaticamente>
```

> ⚠️ **CRÍTICO:** Essa senha aparece **uma única vez**. Salve imediatamente!

Se perder, recupere com:
```bash
sudo tar -O -xvf wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt
```

---

## ✅ Verificar instalação

### Checar se os 3 serviços estão rodando
```bash
sudo systemctl status wazuh-manager
sudo systemctl status wazuh-indexer
sudo systemctl status wazuh-dashboard
```

Todos devem mostrar `active (running)`.

---

## 🌐 Acessar o Dashboard

No browser de qualquer máquina da rede:
```
https://192.168.0.103
```

> ⚠️ Vai aparecer aviso de certificado autoassinado — clique em **Avançado** → **Continuar assim mesmo**. É normal em ambiente de lab.

Login:
- **Usuário:** `admin`
- **Senha:** salva no Passo 4

---

## 🔥 Configurar Firewall (UFW)

Liberar as portas necessárias:
```bash
# SSH para acesso remoto
sudo ufw allow 22/tcp

# Agentes enviam eventos por aqui
sudo ufw allow 1514/tcp

# Agentes buscam configuração por aqui
sudo ufw allow 1515/tcp

# Dashboard web
sudo ufw allow 443/tcp

# API do Wazuh (opcional)
sudo ufw allow 55000/tcp

sudo ufw enable
sudo ufw status
```

---

## 📁 Estrutura de Diretórios do Wazuh

```
/var/ossec/
├── etc/
│   ├── ossec.conf              ← configuração principal
│   ├── decoders/               ← decoders customizados
│   ├── rules/                  ← regras customizadas
│   └── shared/
│       └── default/
│           └── agent.conf      ← config enviada aos agentes
├── logs/
│   ├── alerts/
│   │   └── alerts.log          ← todos os alertas gerados
│   ├── active-responses.log    ← log do active response
│   └── ossec.log               ← log geral do Wazuh
├── ruleset/
│   ├── rules/                  ← regras padrão do Wazuh
│   └── decoders/               ← decoders padrão
└── active-response/
    └── bin/                    ← scripts de resposta automática
```

---

## 🔄 Comandos de Manutenção

```bash
# Reiniciar todos os serviços
sudo systemctl restart wazuh-manager wazuh-indexer wazuh-dashboard

# Ver logs em tempo real
sudo tail -f /var/ossec/logs/ossec.log

# Testar configuração sem reiniciar
sudo /var/ossec/bin/wazuh-analysisd -t

# Ver agentes conectados
sudo /var/ossec/bin/agent_control -l
```

---

## ❌ Desinstalar (se necessário)

```bash
sudo bash ./wazuh-install.sh --uninstall
```
