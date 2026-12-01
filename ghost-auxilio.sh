#!/bin/bash

# Força o terminal a ler o teclado mesmo se rodar via curl
exec < /dev/tty

# ==========================================
# CORES E ESTILOS
# ==========================================
GREEN='\033[1;32m'
RED='\033[1;31m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
PURPLE='\033[1;35m'
RESET='\033[0m'
BOLD='\033[1m'

# Variáveis Globais
FF_PKG="com.dts.freefireth"
FF_MAX_PKG="com.dts.freefiremax"
API_URL="https://ghostcheats.de.deplexo.com/api/external-ap"

# ==========================================
# VERIFICAÇÃO DE DEPENDÊNCIAS (SILENCIOSO)
# ==========================================
check_dependencies() {
    clear
    echo -e "${CYAN}Iniciando Ghost Auxílio...${RESET}"
    
    # Verifica e instala ADB, CURL e JQ silenciosamente
    local need_install=0
    if ! command -v adb &> /dev/null; then need_install=1; fi
    if ! command -v curl &> /dev/null; then need_install=1; fi
    if ! command -v jq &> /dev/null; then need_install=1; fi

    if [ "$need_install" -eq 1 ]; then
        echo -e "${YELLOW}Abaixando dependências...${RESET}"
        pkg update -y >/dev/null 2>&1
        pkg install android-tools curl jq -y >/dev/null 2>&1
    fi
}

# ==========================================
# FUNÇÕES DE SISTEMA
# ==========================================
check_adb() {
    local devices=$(adb devices | grep -w "device" | wc -l)
    if [ "$devices" -eq 0 ]; then return 1; fi
    return 0
}

get_hwid() {
    # Pega o Android ID via ADB
    local hwid=$(adb shell settings get secure android_id 2>/dev/null | tr -d '\r')
    if [ -z "$hwid" ]; then
        # Fallback caso falhe
        hwid=$(adb shell "settings get secure android_id" 2>/dev/null | tr -d '\r')
    fi
    echo "$hwid"
}

# ==========================================
# SISTEMA DE LOGIN
# ==========================================
do_login() {
    while true; do
        clear
        echo -e "${GREEN}========================================${RESET}"
        echo -e "${GREEN}        GHOST AUXÍLIO - LOGIN           ${RESET}"
        echo -e "${GREEN}========================================${RESET}"
        
        if ! check_adb; then
            echo -e "${RED}[!] ADB Desconectado. Conecte novamente.${RESET}"
            sleep 2
            return 1
        fi

        local hwid=$(get_hwid)
        if [ -z "$hwid" ] || [ "$hwid" = "null" ]; then
            echo -e "${RED}[!] Erro ao ler o HWID do dispositivo.${RESET}"
            sleep 2
            return 1
        fi

        echo -e "Dispositivo: ${CYAN}$hwid${RESET}"
        echo -e "Digite '0' para voltar ao menu.\n"
        
        read -p "Insira sua KEY: " user_key
        if [ "$user_key" = "0" ]; then return 1; fi
        if [ -z "$user_key" ]; then continue; fi

        echo -e "\n${YELLOW}Validando Key...${RESET}"

        # Requisição POST via CURL
        local response=$(curl -s -X POST "$API_URL" \
            -H "Content-Type: application/json" \
            -H "Accept: application/json" \
            -d "{\"key\": \"$user_key\", \"hwid\": \"$hwid\"}")

        # Verifica se a resposta contém success ou valid = true
        local is_valid=$(echo "$response" | jq -r '.valid // .success // false' 2>/dev/null)
        local msg=$(echo "$response" | jq -r '.message // empty' 2>/dev/null)

        if [ "$is_valid" = "true" ]; then
            echo -e "${GREEN}[✓] Autenticado com sucesso!${RESET}"
            sleep 1
            return 0
        else
            echo -e "${RED}[X] Falha na autenticação.${RESET}"
            if [ -n "$msg" ]; then echo -e "Msg: ${YELLOW}$msg${RESET}"; fi
            sleep 3
        fi
    done
}

# ==========================================
# SISTEMA BYPASS (REMOVE TWEAKS)
# ==========================================
do_bypass() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    clear
    echo -e "${PURPLE}=== BYPASS / RESTAURAR SISTEMA ===${RESET}"
    echo -e "${YELLOW}[*] Removendo otimizações e voltando ao padrão...${RESET}"
    
    # Reseta DPI
    adb shell wm density reset >/dev/null 2>&1
    # Reseta animações
    adb shell settings put global window_animation_scale 1.0 >/dev/null 2>&1
    adb shell settings put global transition_animation_scale 1.0 >/dev/null 2>&1
    adb shell settings put global animator_duration_scale 1.0 >/dev/null 2>&1
    # Reseta pointer speed
    adb shell settings put system pointer_speed 0 >/dev/null 2>&1
    adb shell settings put secure long_press_timeout 500 >/dev/null 2>&1
    
    # Limpa cache do sistema
    adb shell pm trim-caches 999999999 >/dev/null 2>&1
    
    echo -e "${GREEN}[✓] Sistema restaurado. Tweaks removidos.${RESET}"
    echo -e "${GREEN}[✓] Dependências do Termux mantidas intactas.${RESET}"
    sleep 3
}

# ==========================================
# FUNÇÕES DE OTIMIZAÇÃO
# ==========================================
get_installed_ff() {
    local pkgs=$(adb shell pm list packages)
    if echo "$pkgs" | grep -q "com.dts.freefiremax"; then echo "max"
    elif echo "$pkgs" | grep -q "com.dts.freefireth"; then echo "normal"
    else echo "none"; fi
}

do_auxilio() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    echo -e "${YELLOW}[*] Aplicando Auxílio (Calibração de tela e Toque)...${RESET}"
    adb shell settings put system pointer_speed 7
    adb shell settings put secure long_press_timeout 400
    adb shell wm density 420
    echo -e "${GREEN}[✓] Calibração de toque e DPI aplicada.${RESET}"
    sleep 2
}

do_precision() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    echo -e "${YELLOW}[*] Otimizando Input e Game Mode...${RESET}"
    adb shell settings put global window_animation_scale 0.5
    adb shell settings put global transition_animation_scale 0.5
    adb shell settings put global animator_duration_scale 0.5
    adb shell device_config put game_overlay "$FF_PKG" mode=2,fps=90
    adb shell device_config put game_overlay "$FF_MAX_PKG" mode=2,fps=90
    echo -e "${GREEN}[✓] Precisão e Input otimizados.${RESET}"
    sleep 2
}

do_hs_legit() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    echo -e "${YELLOW}[*] Aplicando HS Legit...${RESET}"
    local game=$(get_installed_ff)
    if [ "$game" = "max" ]; then adb shell cmd package compile -m speed -f $FF_MAX_PKG
    elif [ "$game" = "normal" ]; then adb shell cmd package compile -m speed -f $FF_PKG; fi
    adb shell am force-stop $FF_PKG
    adb shell am force-stop $FF_MAX_PKG
    echo -e "${GREEN}[✓] HS Legit aplicado.${RESET}"
    sleep 2
}

do_otimizacao() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    echo -e "${YELLOW}[*] Rodando Otimização Profunda...${RESET}"
    local game=$(get_installed_ff)
    if [ "$game" = "max" ]; then adb shell cmd package compile -m speed -f $FF_MAX_PKG
    else adb shell cmd package compile -m speed -f $FF_PKG; fi
    adb shell pm trim-caches 999999999
    adb shell sync
    echo -e "${GREEN}[✓] Otimização concluída.${RESET}"
    sleep 2
}

do_reduzir_lag() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    echo -e "${YELLOW}[*] Reduzindo Lag...${RESET}"
    adb shell am kill-all
    adb shell pm trim-caches 999999999
    adb shell settings put system screen_off_timeout 600000
    echo -e "${GREEN}[✓] Lag reduzido.${RESET}"
    sleep 2
}

do_ant_lag_vtt() {
    if ! check_adb; then echo -e "${RED}[!] ADB Desconectado.${RESET}"; sleep 2; return; fi
    clear
    echo -e "${PURPLE}=== ANT LAG VTT (CTRL+C para parar) ===${RESET}"
    local cmds=(
        "pm trim-caches 100000000"
        "settings put global window_animation_scale 0.0"
        "settings put global transition_animation_scale 0.0"
        "settings put global animator_duration_scale 0.0"
        "logcat -c"
        "sync"
        "dumpsys batterystats --reset"
        "am kill-all"
        "settings put system pointer_speed 7"
    )
    trap "echo -e '\n${RED}[!] Ant Lag VTT finalizado.${RESET}'; return" INT
    while true; do
        local idx=$((RANDOM % ${#cmds[@]}))
        local cmd="${cmds[$idx]}"
        local out=$(adb shell $cmd 2>/dev/null)
        echo -e "${CYAN}[$(date +"%H:%M:%S")]${RESET} ${YELLOW}VTT:${RESET} $cmd"
        sleep $((RANDOM % 3 + 2))
    done
}

# ==========================================
# CONEXÃO INICIAL
# ==========================================
setup_connection() {
    clear
    echo -e "${GREEN}========================================${RESET}"
    echo -e "${GREEN}    GHOST AUXÍLIO - CONECTAR ADB        ${RESET}"
    echo -e "${GREEN}========================================${RESET}"
    echo -e "1) Conectar via Wi-Fi (Android 11+)"
    echo -e "2) Já está conectado (via USB/OTG)"
    echo -e "3) Sair"
    read -p "Escolha: " opt
    
    case $opt in
        1)
            echo -e "\n${YELLOW}Vá em Opções do Desenvolvedor > Depuração sem fio > Emparelhar.${RESET}"
            read -p "Digite o IP e Porta (ex: 192.168.1.5:4321): " ip_port
            adb connect "$ip_port"
            sleep 2
            ;;
        2) ;;
        3) exit 0 ;;
    esac
}

# ==========================================
# LOOP PRINCIPAL
# ==========================================

# 1. Prepara dependências
check_dependencies

# 2. Verifica ADB (se não tiver, pede conexão)
if ! check_adb; then
    setup_connection
    if ! check_adb; then
        echo -e "\n${RED}[!] Falha na conexão ADB. Saindo...${RESET}"
        sleep 3
        exit 1
    fi
fi

# 3. Tela de Login Obrigatória
if ! do_login; then
    exit 0
fi

# 4. Menu Principal
while true; do
    clear
    echo -e "${GREEN}========================================${RESET}"
    echo -e "${GREEN}         GHOST AUXÍLIO - MENU           ${RESET}"
    echo -e "${GREEN}========================================${RESET}"
    
    if check_adb; then
        echo -e "Status ADB: ${GREEN}CONECTADO${RESET}"
    else
        echo -e "Status ADB: ${RED}DESCONECTADO${RESET}"
    fi

    local jogo=$(get_installed_ff 2>/dev/null)
    if [ "$jogo" = "max" ]; then
        echo -e "Jogo: ${YELLOW}FREE FIRE MAX${RESET}"
    elif [ "$jogo" = "normal" ]; then
        echo -e "Jogo: ${YELLOW}FREE FIRE NORMAL${RESET}"
    else
        echo -e "Jogo: ${RED}Nenhum FF instalado${RESET}"
    fi

    echo -e "${GREEN}========================================${RESET}"
    echo -e "1) ${CYAN}Auxílio${RESET}"
    echo -e "2) ${CYAN}Precision${RESET}"
    echo -e "3) ${CYAN}HS Legit${RESET}"
    echo -e "4) ${CYAN}Otimização Geral${RESET}"
    echo -e "5) ${CYAN}Reduzir Lag${RESET}"
    echo -e "6) ${CYAN}Ant Lag VTT${RESET}"
    echo -e "7) ${PURPLE}Bypass${RESET} (Restaurar Sistema)"
    echo -e "0) ${RED}Sair${RESET}"
    echo -e "${GREEN}========================================${RESET}"
    read -p "Opção: " menu_opt
    
    case $menu_opt in
        1) do_auxilio ;;
        2) do_precision ;;
        3) do_hs_legit ;;
        4) do_otimizacao ;;
        5) do_reduzir_lag ;;
        6) do_ant_lag_vtt ;;
        7) do_bypass ;;
        0) exit 0 ;;
        *) echo -e "${RED}[!] Opção inválida.${RESET}"; sleep 1 ;;
    esac
done
