#!/bin/bash

TREINO="${1:-treino.txt}"
SAIDA="abreviaturas_contracao.txt"

if [ ! -f "$TREINO" ]; then
    echo "Erro: Ficheiro '$TREINO' não encontrado."
    exit 1
fi

# 1. Extrai palavras, converte para minúsculas, conta frequência (mais frequentes primeiro)
# 2. Usa awk para remover vogais e evitar colisões de abreviaturas
tr -cs 'A-Za-zÀ-ÖØ-öø-ÿ' '\n' < "$TREINO" | \
tr '[:upper:]ÀÁÂÃÉÊÍÓÔÕÚÇ' '[:lower:]àáâãéêíóôõúç' | \
grep -E '^[a-zàáâãéêíóôõúç]{3,}$' | \
sort | uniq -c | sort -nr | \
awk '{
    palavra = $2
    abrev = palavra
    # Remove todas as vogais (simples e acentuadas)
    gsub(/[aeiouàáâãéêíóôõú]/, "", abrev)
    
    # Só guarda se sobrar pelo menos 1 consoante, poupar letras e a abreviatura ainda não existir
    if (length(abrev) > 0 && length(abrev) < length(palavra) && !(abrev in usadas)) {
        usadas[abrev] = 1
        print abrev "\t" palavra
    }
}' | sort > "$SAIDA"

echo "Ficheiro '$SAIDA' gerado com sucesso!"
echo "Total de abreviaturas geradas: $(wc -l < "$SAIDA")"
echo "Primeiras 10 linhas de exemplo:"
head -n 10 "$SAIDA"
