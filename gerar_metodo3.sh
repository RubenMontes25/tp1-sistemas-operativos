#!/bin/bash

TREINO="${1:-treino.txt}"
SAIDA="abreviaturas_metodo3.txt"

if [ ! -f "$TREINO" ]; then
    echo "Erro: Ficheiro '$TREINO' não encontrado."
    exit 1
fi

# 1. Extrai palavras, converte para minúsculas e ordena por frequência (mais comuns primeiro)
# 2. Preserva a 1.ª letra (vogal ou consoante) e remove as vogais do resto da palavra
tr -cs 'A-Za-zÀ-ÖØ-öø-ÿ' '\n' < "$TREINO" | \
tr '[:upper:]ÀÁÂÃÉÊÍÓÔÕÚÇ' '[:lower:]àáâãéêíóôõúç' | \
grep -E '^[a-zàáâãéêíóôõúç]{4,}$' | \
sort | uniq -c | sort -nr | \
awk '{
    palavra = $2
    primeira = substr(palavra, 1, 1)
    resto = substr(palavra, 2)
    
    # Remove vogais apenas a partir da segunda letra
    gsub(/[aeiouàáâãéêíóôõú]/, "", resto)
    abrev = primeira resto
    
    # Guarda apenas se poupar pelo menos 2 caracteres e não houver colisão
    if (length(abrev) <= length(palavra) - 2 && !(abrev in usadas)) {
        usadas[abrev] = 1
        print abrev "\t" palavra
    }
}' | sort > "$SAIDA"

echo "Ficheiro '$SAIDA' gerado com sucesso!"
echo "Total de abreviaturas geradas: $(wc -l < "$SAIDA")"
echo "Primeiras 10 linhas de exemplo:"
head -n 10 "$SAIDA"
