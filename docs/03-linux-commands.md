# 03 — Referência de Comandos Linux

> Todos os comandos usados no lab com explicação detalhada.

---

## 🌐 Rede

### Descobrir seu IP
```bash
ip a
# Mostra todas as interfaces de rede e seus IPs

ip a | grep "inet "
# Filtra só as linhas com endereços IP
```

### Descobrir o gateway (roteador)
```bash
ip route | grep default
# Mostra o IP do roteador
```

### Testar conectividade
```bash
ping 192.168.0.102
# Envia pacotes ICMP para testar se o host está online

ping -c 4 192.168.0.102
# Envia exatamente 4 pacotes e para
```

---

## 🔍 Reconhecimento de Rede (Nmap)

### Descobrir hosts ativos na rede
```bash
nmap -sn 192.168.0.0/24
# -sn = ping scan (sem scan de portas)
# /24 = varre todos os IPs de .1 a .254
```

### Scan de portas básico
```bash
nmap 192.168.0.102
# Escaneia as 1000 portas mais comuns
```

### Scan stealth (SYN scan)
```bash
nmap -sS 192.168.0.102
# -sS = SYN scan (mais rápido e discreto)
# Requer root/sudo
```

### Scan completo com detecção de OS e serviços
```bash
nmap -A 192.168.0.102
# -A = habilita detecção de OS, versão de serviços e scripts
```

### Scan de porta específica
```bash
nmap -p 22 192.168.0.102
# Verifica apenas a porta 22 (SSH)

nmap -p 22,80,443 192.168.0.102
# Verifica as portas 22, 80 e 443
```

---

## 🔑 SSH

### Conectar em outra máquina
```bash
ssh usuario@192.168.0.102
# Conecta na porta padrão 22

ssh -p 2222 usuario@192.168.0.102
# Conecta em porta diferente
```

### Executar comando remoto sem abrir shell
```bash
ssh usuario@192.168.0.102 "comando aqui"
# Exemplo:
ssh willi@192.168.0.102 "ipconfig"
```

### Transferir arquivo para outra máquina (SCP)
```bash
scp arquivo.txt usuario@192.168.0.102:C:/Users/usuario/Desktop/
# Envia arquivo local para o Desktop do Windows

scp usuario@192.168.0.102:C:/Users/usuario/arquivo.txt ~/Desktop/
# Baixa arquivo do Windows para o Desktop local
```

### Transferir pasta inteira
```bash
scp -r pasta/ usuario@192.168.0.102:C:/Users/usuario/Desktop/
# -r = recursivo (copia pasta e todo o conteúdo)
```

### Encerrar conexão SSH
```bash
exit
# Volta para o terminal local
```

---

## 💣 Brute Force (Hydra)

### Brute force SSH básico
```bash
hydra -l usuario -P /usr/share/wordlists/rockyou.txt ssh://192.168.0.102
# -l = login (usuário)
# -P = arquivo com senhas
```

### Com verbose e threads controladas
```bash
hydra -l wills -P /usr/share/wordlists/rockyou.txt ssh://192.168.0.102 -t 4 -V
# -t 4 = 4 threads paralelas
# -V = verbose (mostra cada tentativa)
```

### Descompactar o rockyou.txt
```bash
sudo gunzip /usr/share/wordlists/rockyou.txt.gz
# O arquivo vem compactado no Kali por padrão
```

---

## 🔒 Firewall (UFW)

### Ver status do firewall
```bash
sudo ufw status
sudo ufw status verbose
# Mostra regras detalhadas
```

### Ativar/desativar
```bash
sudo ufw enable
sudo ufw disable
```

### Liberar porta
```bash
sudo ufw allow 22/tcp
sudo ufw allow 443/tcp
sudo ufw allow 1514/tcp
```

### Bloquear IP específico
```bash
sudo ufw deny from 192.168.0.106
# Bloqueia todo tráfego do IP
```

### Remover regra
```bash
sudo ufw delete deny from 192.168.0.106
sudo ufw delete allow 22/tcp
```

---

## 📋 Systemctl (Gerenciar Serviços)

### Ver status de um serviço
```bash
sudo systemctl status wazuh-manager
sudo systemctl status ssh
sudo systemctl status wazuh-agent
```

### Iniciar/parar/reiniciar
```bash
sudo systemctl start wazuh-manager
sudo systemctl stop wazuh-manager
sudo systemctl restart wazuh-manager
```

### Habilitar na inicialização
```bash
sudo systemctl enable ssh
# Faz o serviço iniciar automaticamente com o sistema
```

### Verificar logs do serviço
```bash
sudo journalctl -xeu wazuh-manager.service
sudo journalctl -xeu wazuh-manager.service | tail -20
# tail -20 = mostra só as últimas 20 linhas
```

---

## 📁 Arquivos e Diretórios

### Listar arquivos
```bash
ls
ls -la
# -l = formato longo (permissões, tamanho, data)
# -a = mostra arquivos ocultos
```

### Ver conteúdo de arquivo
```bash
cat arquivo.txt
# Mostra tudo de uma vez

tail -f arquivo.log
# Mostra o final do arquivo e atualiza em tempo real
# Ctrl+C para sair

tail -n 20 arquivo.log
# Mostra as últimas 20 linhas

head -n 20 arquivo.log
# Mostra as primeiras 20 linhas
```

### Editar arquivo
```bash
sudo nano /caminho/arquivo.conf
# Ctrl+O = salvar
# Ctrl+X = sair
# Ctrl+W = buscar
```

### Buscar texto em arquivo
```bash
grep "texto" arquivo.log
# Busca "texto" no arquivo

grep -r "texto" /pasta/
# Busca recursivamente em todos os arquivos da pasta

grep -i "texto" arquivo.log
# -i = ignora maiúsculas/minúsculas

grep -n "texto" arquivo.log
# -n = mostra o número da linha

grep "texto" arquivo.log | tail -10
# Combina grep com tail — mostra últimas 10 ocorrências
```

### Criar arquivo/pasta
```bash
mkdir pasta
mkdir -p pasta/subpasta/outra
# -p = cria toda a estrutura de uma vez

touch arquivo.txt
# Cria arquivo vazio
```

### Permissões
```bash
sudo chmod 750 script.sh
# 7 = dono pode ler/escrever/executar
# 5 = grupo pode ler/executar
# 0 = outros não podem nada

sudo chown root:wazuh script.sh
# Muda dono para root e grupo para wazuh
```

---

## 🖥️ Sistema

### Ver processos rodando
```bash
ps aux
ps aux | grep wazuh
# Filtra processos do Wazuh
```

### Ver uso de memória
```bash
free -h
# -h = human readable (GB, MB, etc)
```

### Ver uso de disco
```bash
df -h
# Mostra espaço disponível em cada partição
```

### Ver usuário atual
```bash
whoami
hostname
```

### Histórico de comandos
```bash
history
history | grep "ssh"
# Filtra comandos SSH do histórico
```

---

## 🔧 Wazuh — Comandos Específicos

### Verificar agentes conectados
```bash
sudo /var/ossec/bin/agent_control -l
```

### Reiniciar agente específico
```bash
sudo /var/ossec/bin/agent_control -R -u 001
# -u 001 = agente com ID 001
```

### Informações do agente
```bash
sudo /var/ossec/bin/agent_control -i 001
```

### Testar configuração
```bash
sudo /var/ossec/bin/wazuh-analysisd -t
# Testa se o ossec.conf está válido sem iniciar o serviço
```

### Testar decoder/regras
```bash
sudo /var/ossec/bin/wazuh-logtest
# Abre interface interativa para testar logs
# Cole uma linha de log e veja qual regra dispara
# Ctrl+C para sair
```

### Ver logs de alertas
```bash
sudo tail -f /var/ossec/logs/alerts/alerts.log
sudo grep "100001" /var/ossec/logs/alerts/alerts.log | tail -10
```

### Ver logs do active-response
```bash
sudo tail -f /var/ossec/logs/active-responses.log
```

### Ver logs gerais do Wazuh
```bash
sudo tail -f /var/ossec/logs/ossec.log
```

### Listar comandos de active-response disponíveis
```bash
sudo ls /var/ossec/active-response/bin/
```

---

## 🐍 Python — Servidor HTTP temporário

```bash
# Compartilhar arquivos na rede rapidamente
cd /pasta/com/arquivos
python3 -m http.server 8080

# Acesse no browser de outra máquina:
# http://192.168.0.103:8080
```

---

## ⌨️ Atalhos Úteis no Terminal

| Atalho | Função |
|--------|--------|
| `Ctrl+C` | Cancela o comando atual |
| `Ctrl+Z` | Pausa o processo (manda para background) |
| `Ctrl+L` | Limpa a tela |
| `Tab` | Autocomplete de comandos e caminhos |
| `↑ / ↓` | Navega no histórico de comandos |
| `Ctrl+R` | Busca no histórico |
| `!!` | Repete o último comando |
| `sudo !!` | Repete o último comando com sudo |
