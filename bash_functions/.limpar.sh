# Atalhos para as operações de remoção e limpeza do APT.
limpar() {
    local acao="${1:-ajuda}"

    if ! command -v apt >/dev/null 2>&1; then
        printf 'O comando apt não está disponível neste sistema.\n' >&2
        return 127
    fi

    case "$acao" in
        remove|remover)
            shift
            if (($# == 0)); then
                printf 'Uso: limpar remove <pacote> [pacote...]\n' >&2
                return 2
            fi
            sudo apt remove "$@"
            ;;
        clean)
            if (($# != 1)); then
                printf 'Uso: limpar clean\n' >&2
                return 2
            fi
            sudo apt clean
            ;;
        autoremove)
            if (($# != 1)); then
                printf 'Uso: limpar autoremove\n' >&2
                return 2
            fi
            sudo apt autoremove
            ;;
        autoclean)
            if (($# != 1)); then
                printf 'Uso: limpar autoclean\n' >&2
                return 2
            fi
            sudo apt autoclean
            ;;
        ajuda|help|-h|--help)
            cat <<'AJUDA'
Uso:
  limpar remove <pacote> [pacote...]  Remove pacotes instalados
  limpar clean                        Limpa todo o cache local de pacotes
  limpar autoremove                   Remove dependências não mais necessárias
  limpar autoclean                    Remove pacotes antigos do cache
AJUDA
            ;;
        *)
            printf 'Operação desconhecida: %s\n\n' "$acao" >&2
            printf 'Use: limpar {remove <pacote>|clean|autoremove|autoclean}\n' >&2
            return 2
            ;;
    esac
}
