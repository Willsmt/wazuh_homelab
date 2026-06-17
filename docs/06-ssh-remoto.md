# 06 — Acesso Remoto via SSH

> Configure o SSH para acessar qualquer máquina do lab remotamente.

---

## 🔑 O que é SSH?

**SSH (Secure Shell)** é um protocolo que permite acessar e controlar uma máquina remotamente via terminal, de forma **criptografada**.

```
Você (cliente SSH)              Máquina remota (servidor SSH)
        │                                    │
        │  ssh usuario@192.168.0.102         │
        │───────────────────────────────────►│
        │                                    │
        │ ◄─── terminal da máquina remota ── │
        │      aparece aqui no seu terminal  │
```

---

## 🐧 SSH: Ubuntu → Windows

### Passo 1 — Instalar OpenSSH Server no Windows

No PowerShell do Windows como **Administrador**:
```powershell
# Instalar o servidor SSH
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0

# Iniciar o serviço
Start-Service sshd

# Configurar para iniciar automático
Set-Service -Name sshd -StartupType Automatic

# Liberar no firewall do Windows
New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22

# Verificar que está rodando
Get-Service sshd
```

### Passo 2 — Conectar do Ubuntu no Windows

```bash
# No terminal do Ubuntu
ssh willi@192.168.0.102
# Na primeira conexão: digita "yes" para aceitar a chave
# Depois: digita a senha do usuário Windows
```

### Executar comando remoto sem abrir shell
```bash
ssh willi@192.168.0.102 "powershell -Command \"Get-Service WazuhSvc\""
```

---

## 🪟 SSH: Windows → Ubuntu

### Passo 1 — Instalar OpenSSH Server no Ubuntu

```bash
# Instalar
sudo apt install openssh-server -y

# Habilitar e iniciar
sudo systemctl enable ssh
sudo systemctl start ssh

# Verificar status
sudo systemctl status ssh
```

### Passo 2 — Conectar do Windows no Ubuntu

No PowerShell do Windows:
```powershell
ssh willians@192.168.0.103
# digita "yes" na primeira conexão
# depois digita a senha do Ubuntu
```

---

## 🐉 SSH: Windows → Kali

### Passo 1 — Ativar SSH no Kali

```bash
# No terminal do Kali
sudo systemctl enable ssh
sudo systemctl start ssh
sudo systemctl status ssh
```

### Passo 2 — Conectar do Windows no Kali

```powershell
ssh kali@192.168.0.106
```

---

## 📦 Transferir Arquivos (SCP)

### Ubuntu → Windows
```bash
# Enviar arquivo do Ubuntu para o Desktop do Windows
scp ~/arquivo.png willi@192.168.0.102:C:/Users/willi/Desktop/

# Enviar pasta inteira
scp -r ~/pasta/ willi@192.168.0.102:C:/Users/willi/Desktop/
```

### Windows → Ubuntu
```powershell
# Enviar arquivo do Windows para o Desktop do Ubuntu
scp C:\Users\willi\arquivo.txt willians@192.168.0.103:/home/willians/Desktop/
```

### Ubuntu → Ubuntu (ou Kali)
```bash
scp ~/arquivo.txt kali@192.168.0.106:/home/kali/Desktop/
```

---

## 🌐 Alternativa: Servidor HTTP Temporário

Quando o SCP não funciona, compartilhe arquivos via HTTP:

```bash
# No Ubuntu, na pasta com o arquivo
cd ~/Imagens/Capturas\ de\ tela/
python3 -m http.server 8080

# Liberar no firewall
sudo ufw allow 8080/tcp
```

Acesse no browser de qualquer máquina:
```
http://192.168.0.103:8080
```

Clique no arquivo para baixar. Quando terminar:
```bash
# Ctrl+C para parar o servidor
# Remover regra do firewall
sudo ufw delete allow 8080/tcp
```

---

## 🔒 Segurança do SSH

### O SSH é seguro?

| Situação | Risco |
|----------|-------|
| Rede local sem port forwarding | ✅ Baixo |
| Senha fraca | ⚠️ Médio |
| Exposto na internet (port forwarding) | ❌ Alto |
| Bots varrem porta 22 na internet 24h/dia | ❌ Alto |

### Boas práticas

```bash
# Desabilitar SSH quando não precisar
sudo systemctl stop ssh
sudo systemctl disable ssh

# Ou no Windows
Stop-Service sshd
Set-Service -Name sshd -StartupType Disabled
```

---

## 🗺️ Mapa de Conexões do Lab

```
Windows (192.168.0.102)
    │
    ├──► ssh willians@192.168.0.103  ──► Ubuntu
    │
    └──► ssh kali@192.168.0.106      ──► Kali

Ubuntu (192.168.0.103)
    │
    ├──► ssh willi@192.168.0.102     ──► Windows
    │
    └──► ssh kali@192.168.0.106      ──► Kali

Kali (192.168.0.106)
    │
    ├──► ssh willi@192.168.0.102     ──► Windows (alvo)
    │
    └──► ssh willians@192.168.0.103  ──► Ubuntu
```
