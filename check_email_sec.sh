#!/bin/bash

if [ -z "$1" ]; then
  echo "Uso: ./check_email_sec.sh <dominio>"
  echo "Esempio: ./check_email_sec.sh google.com"
  exit 1
fi

DOMINIO=$1

echo "=========================================="
echo "🔍 Recon DNS SPF & DMARC per: $DOMINIO"
echo "=========================================="

echo -e "\n[+] Record SPF:"
SPF=$(dig +short TXT "$DOMINIO" | grep "v=spf1")
if [ -n "$SPF" ]; then
  echo "$SPF"
else
  echo "⚠️  Nessun record SPF trovato (Rischio Spoofing!)"
fi

echo -e "\n[+] Record DMARC:"
DMARC=$(dig +short TXT "_dmarc.$DOMINIO" | grep "v=DMARC1")
if [ -n "$DMARC" ]; then
  echo "$DMARC"
else
  echo "⚠️  Nessun record DMARC trovato (Rischio Spoofing!)"
fi
echo ""
