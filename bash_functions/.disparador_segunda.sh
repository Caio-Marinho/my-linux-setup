# Executa atualizar automaticamente uma vez por segunda-feira.
# Esta função é independente de atualizar, que continua disponível manualmente
# em qualquer dia da semana.
disparador_segunda() {
    local log_dir="$HOME/.local/state/disparadores"
    local log_file="$log_dir/tarefa_segunda.log"
    local lock_file="$log_dir/tarefa_segunda.lock"
    local hoje_data
    local hoje_num
    local rc

    hoje_data=$(date +%F)
    hoje_num=$(date +%u) # 1 = segunda-feira

    [[ "$hoje_num" == "1" ]] || return 0
    command -v flock >/dev/null 2>&1 || return 0
    mkdir -p "$log_dir" || return 0

    # Qualquer tentativa registrada para hoje impede uma segunda chamada automática.
    if grep -Fq -- "| ${hoje_data} | segunda |" "$log_file" 2>/dev/null; then
        return 0
    fi

    (
        flock -n 9 || exit 0

        # Outra sessão pode ter começado enquanto esta aguardava o lock.
        if grep -Fq -- "| ${hoje_data} | segunda |" "$log_file" 2>/dev/null; then
            exit 0
        fi

        printf '%s | %s | segunda | STATUS=STARTED\n' \
            "$(date '+%Y-%m-%d %H:%M:%S')" "$hoje_data" >> "$log_file"

        # A saída de atualizar fica no terminal; o arquivo guarda apenas horários e status.
        if atualizar; then
            printf '%s | %s | segunda | STATUS=OK\n' \
                "$(date '+%Y-%m-%d %H:%M:%S')" "$hoje_data" >> "$log_file"
        else
            rc=$?
            printf '%s | %s | segunda | STATUS=ERROR (rc=%s)\n' \
                "$(date '+%Y-%m-%d %H:%M:%S')" "$hoje_data" "$rc" >> "$log_file"
        fi
    ) 9>"$lock_file"
}
