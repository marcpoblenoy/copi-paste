
#!/bin/bash

set -e

pause() {
    echo
    read -r -p "Prem ENTER per continuar..."
}

paso() {
    clear
    echo "=========================================="
    echo "$1"
    echo "=========================================="
    echo
    shift

    echo "$ $*"
    echo

    "$@"

    pause
}

actividad1() {
    paso "1.1 - Actualitzar els repositoris" \
        sudo apt update

    paso "1.2 - Instal·lar htop" \
        sudo apt install htop

    paso "1.2 - Executar htop" \
        htop

    paso "1.3 - Actualitzar el sistema" \
        sudo apt upgrade

    paso "1.4 - Desinstal·lar htop" \
        sudo apt remove htop

    paso "1.5 - Esborrar completament htop" \
        sudo apt purge htop
}

actividad2() {
    paso "2.1 - Eines de compilacio" \
        sudo apt install build-essential

    paso "2.1 - Dependencies addicionals" \
        sudo apt install pkg-config libgnutls28-dev

    mkdir -p "$HOME/practica-wget"
    cd "$HOME/practica-wget"

    paso "2.2 - Baixar el codi font" \
        wget -O wget-1.21.1.tar.gz https://ftp.gnu.org/gnu/wget/wget-1.21.1.tar.gz

    paso "2.2 - Extreure el fitxer" \
        tar -xzf wget-1.21.1.tar.gz

    paso "2.2 - Entrar al directori" \
        cd wget-1.21.1

    paso "2.2 - Comprovar el directori" \
        pwd

    paso "2.3 - Configurar wget" \
        ./configure

    paso "2.3 - Compilar wget" \
        make

    paso "2.3 - Instal·lar wget" \
        sudo make install

    hash -r

    paso "2.3 - Comprovar la versio" \
        wget --version

    paso "2.3 - Demostrar la utilitat" \
        wget -O example.html https://example.com

    paso "2.3 - Comprovar la descarrega" \
        ls -lh example.html
}

actividad3() {
    paso "3.1 - Directori /usr/bin" \
        ls /usr/bin

    paso "3.2 - Directori /usr/lib" \
        ls /usr/lib

    paso "3.3 - Directori /etc" \
        ls /etc

    paso "3.4 - Directori ~/.config" \
        ls "$HOME/.config"
}

while true; do
    clear

    echo "=========================================="
    echo "     PRACTICA DE GESTIO DE PROGRAMARI"
    echo "=========================================="
    echo
    echo "1. Gestio de paquets amb APT"
    echo "2. Compilacio de WGET"
    echo "3. Directoris tipics de Linux"
    echo "4. Executar tota la practica"
    echo "0. Sortir"
    echo

    read -r -p "Selecciona una activitat: " opcion

    case "$opcion" in
        1) actividad1 ;;
        2) actividad2 ;;
        3) actividad3 ;;
        4)
            actividad1
            actividad2
            actividad3
            ;;
        0) exit 0 ;;
        *) echo "Opcio incorrecta" ;;
    esac

    echo
    echo "Activitat finalitzada!"
    pause
done
