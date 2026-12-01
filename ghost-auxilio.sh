#!/bin/bash

# Força o terminal a ler o teclado
exec < /dev/tty

# Cores simples e compatíveis
GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
PURPLE='\033[1;35m'
NC='\033[0m'

FF_PKG="com.dts.freefireth"
FF_MAX_PKG="com.dts.freefiremax"
API_URL="https://ghostcheats.de.deplexo.com/api/external-ap"

check_dependencies() {
    clear
    echo -e "${CYAN}[*] Verificando dependências...${NC}"
    pkg update -y >/dev/null 2>&1
    pkg install android-tools curl jq -y >/dev/null 2>&1
}

check_adb() {
    adb devices | grep -w "device" > /dev/null
    return $?
}

get_hwid() {
    adb shell settings get secure android_id 2>/dev/null | tr -d '\r'
}

setup_connection() {
    clear
    echo -e "${CYAN}=== CONECTAR ADB VIA WI-FI ===${NC}"
    echo -e "${YELLOW}1. Vá em Opções do Desenvolvedor > Depuração sem fio.${NC}"
    echo -e "${YELLOW}2. Toque em 'Parear dispositivo com código'.${NC}"
    echo -e "${YELLOW}3. Digite o IP, a Porta e o Código de 6 dígitos exatamente como aparecem na tela.${NC}\n"
    
    read -p "IP e Porta (ex: 192.168.0.10:4321): " pair_port
    read -p "Código de 6 dígitos: " pair_code
    
    echo -e "\n${CYAN}[*] Pareando...${NC}"
    adb pair "$pair_port" "$pair_code"
    
    echo -e "\n${CYAN}[*] Agora veja na tela de 'Depuração sem fio' (a tela anterior) o outro IP e Porta.${NC}"
    read -p "IP e Porta para Conectar (ex: 192.168.0.10:5555): " conn_port
    
    echo -e "\n${CYAN}[*] Conectando...${NC}"
    adb connect "$conn_port"
    
    sleep 1
    if check_adb; then
        echo -e "${GREEN}[✓] Conectado com sucesso!${NC}"
        sleep 1
    else
        echo -e "${RED}[X] Falha na conexão.${NC}"
        echo -e "Tente rodar 'adb connect $conn_port' manualmente no Termux para ver o erro exato."
        exit 1
    fi
}

do_login() {
    clear
    echo -e "${CYAN}=== GHOST AUXÍLIO - LOGIN ===${NC}"
    
    local hwid=$(get_hwid)
    if [ -z "$hwid" ]; then
        echo -e "${RED}[!] Erro ao ler HWID. Reinicie o ADB.${NC}"
        sleep 2
        return 1
    fi

    echo -e "Device ID: ${CYAN}$hwid${NC}\n"
    
    while true; do
        read -p "Digite sua KEY: " user_key
        if [ -z "$user_key" ]; then continue; fi

        echo -e "\n${YELLOW}[*] Validando...${NC}"

        response=$(curl -s -X POST "$API_URL" \
            -H "Content-Type: application/json" \
            -H "Accept: application/json" \
            -d "{\"key\": \"$user_key\", \"hwid\": \"$hwid\"}")

        is_valid=$(echo "$response" | jq -r '.valid // .success // false')
        
        if [ "$is_valid" = "true" ]; then
            echo -e "${GREEN}[✓] Autenticado!${NC}"
            sleep 1
            return 0
        else
            echo -e "${RED}[X] Key inválida ou expirada.${NC}"
            echo -e "Resposta do servidor: $response"
            sleep 2
        fi
    done
}

do_auxilio() {
    clear; echo -e "${CYAN}[*] Aplicando Auxílio...${NC}"
    adb shell settings put system pointer_speed 7
    adb shell settings put secure long_press_timeout 400
    adb shell wm density 420
    echo -e "${GREEN}[✓] Calibração de toque e DPI aplicada.${NC}"; sleep 2
}

do_precision() {
    clear; echo -e "${CYAN}[*] Otimizando Input...${NC}"
    adb shell settings put global window_animation_scale 0.5
    adb shell settings put global transition_animation_scale 0.5
    adb shell settings put global animator_duration_scale 0.5
    adb shell device_config put game_overlay "$FF_PKG" mode=2,fps=90
    adb shell device_config put game_overlay "$FF_MAX_PKG" mode=2,fps=90
    echo -e "${GREEN}[✓] Precisão aplicada.${NC}"; sleep 2
}

do_hs_legit() {
    clear; echo -e "${CYAN}[*] Aplicando HS Legit (Fechando jogo)...${NC}"
    pkgs=$(adb shell pm list packages)
    if echo "$pkgs" | grep -q "$FF_MAX_PKG"; then adb shell cmd package compile -m speed -f $FF_MAX_PKG
    else adb shell cmd package compile -m speed -f $FF_PKG; fi
    adb shell am force-stop $FF_PKG
    adb shell am force-stop $FF_MAX_PKG
    echo -e "${GREEN}[✓] HS Legit aplicado.${NC}"; sleep 2
}

do_otimizacao() {
    clear; echo -e "${CYAN}[*] Otimizando Sistema...${NC}"
    pkgs=$(adb shell pm list packages)
    if echo "$pkgs" | grep -q "$FF_MAX_PKG"; then adb shell cmd package compile -m speed -f $FF_MAX_PKG
    else adb shell cmd package compile -m speed -f $FF_PKG; fi
    adb shell pm trim-caches 999999999
    adb shell sync
    echo -e "${GREEN}[✓] Otimização concluída.${NC}"; sleep 2
}

do_reduzir_lag() {
    clear; echo -e "${CYAN}[*] Reduzindo Lag...${NC}"
    adb shell am kill-all
    adb shell pm trim-caches 999999999
    adb shell settings put system screen_off_timeout 600000
    echo -e "${GREEN}[✓] Lag reduzido.${NC}"; sleep 2
}

do_ant_lag_vtt() {
    clear; echo -e "${CYAN}=== ANT LAG VTT (CTRL+C para parar) ===${NC}"
    while true; do
        adb shell pm trim-caches 100000000
        adb shell logcat -c
        adb shell sync
        adb shell am kill-all
        echo -e "${GREEN}[✓] VTT Tick: Limpou cache e memória.${NC}"
        sleep $((RANDOM % 3 + 2))
    done
}

do_bypass() {
    clear; echo -e "${CYAN}[*] Removendo tweaks...${NC}"
    adb shell wm density reset
    adb shell settings put global window_animation_scale 1.0
    adb shell settings put global transition_animation_scale 1.0
    adb shell settings put global animator_duration_scale 1.0
    adb shell settings put system pointer_speed 0
    adb shell settings put secure long_press_timeout 500
    echo -e "${GREEN}[✓] Sistema restaurado.${NC}"; sleep 2
}

# --- MAIN ---
check_dependencies

if ! check_adb; then
    setup_connection
fi

if ! do_login; then
    exit 0
fi

while true; do
    clear
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}          GHOST AUXÍLIO - MENU          ${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo -e "1) Auxílio"
    echo -e "2) Precision"
    echo -e "3) HS Legit"
    echo -e "4) Otimização Geral"
    echo -e "5) Reduzir Lag"
    echo -e "6) Ant Lag VTT"
    echo -e "7) Bypass (Restaurar)"
    echo -e "0) Sair"
    echo -e "${CYAN}========================================${NC}"
    read -p "Escolha: " opt

    case $opt in
        1) do_auxilio ;;
        2) do_precision ;;
        3) do_hs_legit ;;
        4) do_otimizacao ;;
        5) do_reduzir_lag ;;
        6) do_ant_lag_vtt ;;
        7) do_bypass ;;
        0) exit 0 ;;
        *) echo -e "${RED}Inválido.${NC}"; sleep 1 ;;
    esac
done
