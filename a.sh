
#!/bin/bash

set -Eeuo pipefail

DIR="$HOME/Practica-$(date +%Y%m%d-%H%M%S)"
CAP="$DIR/captures"
LOG="$DIR/logs"
HTML="$DIR/Informe.html"

mkdir -p "$CAP" "$LOG"

if [[ -z "${DISPLAY:-}" ]]; then
    echo "Executa el script des del terminal grafic."
    exit 1
fi

echo "La practica actualitzara el sistema i compilara Wget."
read -r -p "Prem ENTER per començar..."

sudo -v

# Preparar l'eina de captures
if ! command -v xfce4-screenshooter >/dev/null; then
    sudo apt update
    sudo apt install -y xfce4-screenshooter
fi

# Crear document HTML
cat > "$HTML" <<'EOF'
<!DOCTYPE html>
<html lang="ca">
<head>
<meta charset="UTF-8">
<title>Pràctica: Gestió de Programari</title>
<style>
body {
    font-family: Arial, sans-serif;
    max-width: 900px;
    margin: 40px auto;
    padding: 20px;
    line-height: 1.6;
    color: #222;
}
h1 { color: #172554; }
h2 { border-bottom: 2px solid #ddd; }
img {
    width: 100%;
    border: 1px solid #bbb;
    margin-top: 15px;
}
code {
    background: #eee;
    padding: 5px;
}
section {
    margin-bottom: 35px;
    break-inside: avoid;
}
@media print {
    body { margin: 0; }
}
</style>
</head>
<body>
<h1>Pràctica: Gestió de Programari a Ubuntu/Debian</h1>
<p>Nom de l'alumne: __________________</p>
EOF

trap 'echo "</body></html>" >> "$HTML"' EXIT

escape_html() {
    sed -e 's/&/\&amp;/g' \
        -e 's/</\&lt;/g' \
        -e 's/>/\&gt;/g'
}

captura() {
    local id="$1"

    sleep 1
    xfce4-screenshooter \
        --fullscreen \
        --save "$CAP/$id.png"

    test -s "$CAP/$id.png"
}

documentar() {
    local id="$1"
    local titol="$2"
    local resposta="$3"
    local comanda="$4"
    local estat="$5"

    {
        echo "<section>"
        echo "<h3>$titol</h3>"
        echo "<p>$resposta</p>"
        echo "<p><code>"
        printf '%s' "$comanda" | escape_html
        echo "</code></p>"
        echo "<p>Estat: $estat</p>"

        if [[ -s "$CAP/$id.png" ]]; then
            printf '<img src="data:image/png;base64,'
            base64 -w 0 "$CAP/$id.png"
            echo '">'
        fi

        echo "</section>"
    } >> "$HTML"
}

pas() {
    local id="$1"
    local titol="$2"
    local resposta="$3"
    shift 3

    local comanda="$*"
    local rc=0

    clear
    echo "$titol"
    echo
    echo "$ $comanda"
    echo

    "$@" 2>&1 | tee "$LOG/$id.txt" || rc=$?

    # Mostrar la comanda i el resultat real
    # sense que la captura perdi la capçalera.
    clear
    echo "$titol"
    echo
    echo "$ $comanda"
    echo

    local files
    files=$(tput lines 2>/dev/null || echo 24)
    tail -n "$((files > 12 ? files - 8 : 8))" \
        "$LOG/$id.txt"

    echo
    echo "Codi de sortida: $rc"

    captura "$id"

    if (( rc == 0 )); then
        documentar "$id" "$titol" \
            "$resposta" "$comanda" "Correcte"
    else
        documentar "$id" "$titol" \
            "$resposta" "$comanda" "Error ($rc)"

        echo "Error. Consulta $LOG/$id.txt"
        exit "$rc"
    fi
}

# ==========================================
# ACTIVITAT 1 - GESTIO DE PAQUETS
# ==========================================

echo "<h2>1. Gestió de paquets amb apt</h2>" >> "$HTML"

pas "01-apt-update" \
    "1.1 Actualitzar els repositoris" \
    "Actualitza la llista de paquets disponibles i informa de quins paquets tenen actualitzacions disponibles. No instal·la les actualitzacions." \
    sudo apt update

pas "02-apt-install" \
    "1.2 Instal·lar htop" \
    "Instal·la el programa htop i les dependències necessàries." \
    sudo apt install -y htop

# Capturar HTOP mentre esta executant-se
clear

(
    sleep 3
    captura "03-htop"
) &

PID_CAP=$!

RC=0
timeout --foreground 8s htop || RC=$?

wait "$PID_CAP"

if [[ "$RC" != 0 && "$RC" != 124 ]]; then
    exit "$RC"
fi

documentar "03-htop" \
    "1.2 Comprovar htop" \
    "Htop permet monitorar els processos en temps real, visualitzar el consum de CPU, RAM i swap, i gestionar els processos en execució." \
    "htop" "Correcte"

pas "04-apt-upgrade" \
    "1.3 Actualitzar el sistema operatiu" \
    "Les actualitzacions corregeixen errors, solucionen vulnerabilitats de seguretat i milloren l'estabilitat del sistema." \
    sudo apt upgrade -y

pas "05-apt-remove" \
    "1.4 Desinstal·lar htop" \
    "La comanda apt autoremove elimina les dependències instal·lades automàticament que ja no són necessàries." \
    sudo apt remove -y htop

pas "06-apt-purge" \
    "1.5 Esborrar completament htop" \
    "Remove desinstal·la el programa conservant la configuració del sistema. Purge elimina també aquesta configuració, però pot conservar els fitxers personals de l'usuari." \
    sudo apt purge -y htop

# ==========================================
# ACTIVITAT 2 - COMPILACIO DE WGET
# ==========================================

echo "<h2>2. Compilació des del codi font</h2>" >> "$HTML"

pas "07-build-essential" \
    "2.1 Instal·lar les eines necessàries" \
    "Build-essential és un metapaquet que inclou compiladors i eines necessàries per compilar programes, com GCC, G++ i Make." \
    sudo apt install -y build-essential

pas "08-dependencies" \
    "Dependències addicionals" \
    "Instal·lem biblioteques de desenvolupament per permetre la compilació de Wget amb suport HTTPS." \
    sudo apt install -y pkg-config \
        libgnutls28-dev libpcre2-dev \
        libidn2-dev libpsl-dev zlib1g-dev

mkdir -p "$DIR/codi-font"
cd "$DIR/codi-font"

pas "09-wget-download" \
    "2.2 Baixar el codi font" \
    "Descarreguem el fitxer comprimit que conté el codi font de Wget." \
    wget https://ftp.gnu.org/gnu/wget/wget-1.21.1.tar.gz

pas "10-tar" \
    "2.2 Extreure el fitxer" \
    "Tar extreu el contingut del fitxer comprimit amb gzip." \
    tar -xzf wget-1.21.1.tar.gz

cd wget-1.21.1

clear
echo '$ cd wget-1.21.1'
echo '$ pwd'
pwd

captura "11-cd"

documentar "11-cd" \
    "2.2 Entrar al directori" \
    "Accedim al directori que conté el codi font." \
    "cd wget-1.21.1" "Correcte"

pas "12-configure" \
    "2.3 Configurar Wget" \
    "Configure comprova les dependències i prepara els fitxers necessaris per a la compilació." \
    ./configure

pas "13-make" \
    "2.3 Compilar Wget" \
    "Make compila el codi font i genera els fitxers executables." \
    make

pas "14-make-install" \
    "2.3 Instal·lar Wget" \
    "Make install instal·la el programa compilat al sistema." \
    sudo make install

hash -r

pas "15-wget-version" \
    "2.3 Comprovar la instal·lació" \
    "Comprovem la versió de Wget instal·lada a partir del codi font." \
    /usr/local/bin/wget --version

pas "16-wget-demo" \
    "2.3 Demostrar la utilitat de Wget" \
    "Wget permet descarregar fitxers i pàgines web des d'Internet mitjançant la terminal." \
    /usr/local/bin/wget -O exemple.html https://example.com

pas "17-wget-resultat" \
    "Comprovar el fitxer descarregat" \
    "Verifiquem que el fitxer HTML s'ha descarregat correctament." \
    ls -lh exemple.html

# ==========================================
# ACTIVITAT 3 - DIRECTORIS
# ==========================================

echo "<h2>3. Directoris típics de Linux</h2>" >> "$HTML"

pas "18-usr-bin" \
    "3.1 Directori /usr/bin" \
    "Conté principalment fitxers executables i comandes disponibles per als usuaris del sistema." \
    ls /usr/bin

pas "19-usr-lib" \
    "3.2 Directori /usr/lib" \
    "Conté biblioteques i fitxers auxiliars necessaris per al funcionament dels programes." \
    ls /usr/lib

pas "20-etc" \
    "3.3 Directori /etc" \
    "Conté fitxers de configuració del sistema, dels serveis, dels usuaris i de la xarxa." \
    ls /etc

pas "21-config" \
    "3.4 Directori ~/.config" \
    "Conté fitxers de configuració personal de les aplicacions i preferències de l'usuari." \
    ls "$HOME/.config"

# ==========================================
# GENERAR ENTREGA
# ==========================================

echo "</body></html>" >> "$HTML"
trap - EXIT

tar -czf "$DIR/Practica.tar.gz" \
    -C "$DIR" Informe.html captures logs

clear

echo "=========================================="
echo "       PRACTICA FINALITZADA"
echo "=========================================="
echo
echo "Document: $HTML"
echo "Captures: $CAP"
echo "Entrega:  $DIR/Practica.tar.gz"
echo
echo "Captures generades:"
find "$CAP" -name "*.png" | wc -l

xdg-open "$HTML" >/dev/null 2>&1 &
