#!/bin/bash

TREINO="${1:-treino.txt}"
SAIDA="abreviaturas_truncagem.txt"

if [ ! -f "$TREINO" ]; then
    echo "Erro: Ficheiro '$TREINO' não encontrado."
    exit 1
fi

# 1. Extrai palavras únicas em minúsculas (com 3+ letras)
# 2. Conta quantas palavras partilham cada prefixo possível (mínimo 2 letras)
# 3. Escolhe o prefixo mais curto que seja exclusivo de apenas 1 palavra
tr -cs 'A-Za-zÀ-ÖØ-öø-ÿ' '\n' < "$TREINO" | \
tr '[:upper:]ÀÁÂÃÉÊÍÓÔÕÚÇ' '[:lower:]àáâãéêíóôõúç' | \
grep -E '^[a-zàáâãéêíóôõúç]{3,}$' | \
sort -u | \
awk '{
    palavras[NR] = $1
    tam = length($1)
    # Regista todos os prefixos possíveis de cada palavra (a partir de 2 caracteres)
    for (i = 2; i <= tam; i++) {
        pref = substr($1, 1, i)
        contagem[pref]++
    }
}
END {
    for (idx = 1; idx <= NR; idx++) {
        p = palavras[idx]
        tam = length(p)
        # Procura o menor prefixo único (que só ocorre 1 vez no vocabulário)
        for (i = 2; i < tam; i++) {
            pref = substr(p, 1, i)
            if (contagem[pref] == 1) {
                print pref "\t" p
                break
            }
        }
    }
}' | sort > "$SAIDA"

echo "Ficheiro '$SAIDA' gerado com sucesso!"
echo "Total de abreviaturas geradas: $(wc -l < "$SAIDA")"
echo "Primeiras 10 linhas de exemplo:"
head -n 10 "$SAIDA"
