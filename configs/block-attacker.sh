#!/bin/bash
# =============================================================================
# block-attacker.sh
# Script de Active Response do Wazuh para bloquear IPs atacantes via UFW
# 
# Localização: /var/ossec/active-response/bin/block-attacker.sh
# Permissões:  chmod 750 | chown root:wazuh
#
# Como funciona:
#   O Wazuh envia um JSON via stdin quando a regra configurada dispara.
#   O script extrai o IP do atacante e cria uma regra no UFW para bloqueá-lo.
# =============================================================================

LOCAL=`dirname $0`
cd $LOCAL
cd ../

# Lê o JSON enviado pelo Wazuh via stdin
read -r INPUT

# Extrai o IP do atacante do JSON
SRCIP=$(echo $INPUT | grep -oP '"srcip":"\K[^"]+')

# Valida se o IP foi extraído
if [ -z "$SRCIP" ]; then
    echo "$(date) [ERROR] No IP found in input: $INPUT" >> /var/ossec/logs/active-responses.log
    exit 1
fi

echo "$(date) [INFO] Blocking IP: $SRCIP" >> /var/ossec/logs/active-responses.log

# Bloqueia o IP via UFW
sudo ufw deny from $SRCIP

echo "$(date) [SUCCESS] IP $SRCIP blocked successfully" >> /var/ossec/logs/active-responses.log
