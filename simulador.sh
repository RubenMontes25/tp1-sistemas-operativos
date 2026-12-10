#!/bin/bash

TESTE="${1:-teste.txt}"

if [ ! -f "$TESTE" ]; then
    echo "Erro: Ficheiro de teste '$TESTE' não encontrado."
    exit 1
fi

# Normaliza o texto de teste para minúsculas (mantendo espaços e pontuação intactos)
TEXTO_NORM=$(tr '[:upper:]ÀÁÂÃÉÊÍÓÔÕÚÇ' '[:lower:]àáâãéêíóôõúç' < "$TESTE")

simular_abordagem() {
    NOME="$1"
    DICIONARIO="$2"

    if [ ! -f "$DICIONARIO" ]; then
        echo "Erro: Dicionário '$DICIONARIO' não encontrado."
        return
    fi

    echo "=========================================="
    echo "Abordagem: $NOME ($DICIONARIO)"
    echo "=========================================="

    printf "%s\n" "$TEXTO_NORM" | awk -v dic="$DICIONARIO" '
    BEGIN {
        # Carrega o dicionário para memória: mapa[palavra_original] = abreviatura
        while ((getline linha < dic) > 0) {
            split(linha, cols, "\t")
            if (cols[1] != "" && cols[2] != "") {
                mapa[cols[2]] = cols[1]
            }
        }
        close(dic)
    }
    {
        linha = $0
        chars_orig += length(linha)
        nova_linha = ""

        # Percorre a linha separando blocos de letras de pontuação/espaços
        while (match(linha, /[a-zàáâãéêíóôõúç]+/)) {
            antes = substr(linha, 1, RSTART - 1)
            palavra = substr(linha, RSTART, RLENGTH)

            if (palavra in mapa) {
                nova_linha = nova_linha antes mapa[palavra]
                substituidas++
            } else {
                nova_linha = nova_linha antes palavra
            }
            linha = substr(linha, RSTART + RLENGTH)
        }
        nova_linha = nova_linha linha
        chars_abrev += length(nova_linha)
    }
    END {
        poupanca = ((chars_orig - chars_abrev) / chars_orig) * 100
        printf "Palavras substituídas:       %d\n", substituidas
        printf "Caracteres texto original:   %d\n", chars_orig
        printf "Caracteres após substituição:%d\n", chars_abrev
        printf "Poupança de caracteres:      %.2f%%\n\n", poupanca
    }'
}

simular_abordagem "1 - Contração" "abreviaturas_contracao.txt"
simular_abordagem "2 - Truncagem" "abreviaturas_truncagem.txt"
simular_abordagem "3 - Estratégia Livre (Inicial + Consoantes)" "abreviaturas_metodo3.txt"
