#!/bin/bash

# Ficheiro de entrada (se não for passado nenhum argumento, usa corpus.txt)
FICHEIRO="${1:-corpus.txt}"

# Verifica se o ficheiro existe
if [ ! -f "$FICHEIRO" ]; then
    echo "Erro: Ficheiro '$FICHEIRO' não encontrado."
    exit 1
fi

# Conta o número total de linhas do ficheiro
TOTAL_LINHAS=$(wc -l < "$FICHEIRO")

# Calcula 80% das linhas (divisão inteira)
LINHAS_TREINO=$((TOTAL_LINHAS * 80 / 100))

# Extrai as primeiras 80% para treino.txt e as restantes para teste.txt
head -n "$LINHAS_TREINO" "$FICHEIRO" > treino.txt
tail -n +"$((LINHAS_TREINO + 1))" "$FICHEIRO" > teste.txt

echo "Divisão concluída com sucesso!"
echo "Total de linhas: $TOTAL_LINHAS"
echo "Treino (80%): $(wc -l < treino.txt) linhas -> treino.txt"
echo "Teste  (20%): $(wc -l < teste.txt) linhas -> teste.txt"
