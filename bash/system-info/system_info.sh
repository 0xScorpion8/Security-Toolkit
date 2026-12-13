#!/bin/bash
# =====================================================
# system_info.sh
# Collects and displays useful Linux system information
# =====================================================

# ---------- Bonus 1: Ask for the user's name ----------
echo -n "Enter your name: "
read NAME
echo "Welcome, $NAME!"
echo

# ---------- Collect information using variables + command substitution ----------
USER_NAME=$(whoami)
CURRENT_DIR=$(pwd)
CURRENT_DATE=$(date)
CURRENT_SHELL=$SHELL
HOST_NAME=$(hostname)
DISTRO=$(cat /etc/os-release | grep PRETTY_NAME | cut -d= -f2 | tr -d '"')
FILE_COUNT=$(ls | wc -l)
DIR_PERMS=$(ls -ld .)
DISK_USAGE=$(df -h)
MEM_USAGE=$(free -h)

# ---------- Function that prints the full report ----------
print_report() {
    echo "================================="
    echo "Linux System Information"
    echo "================================="
    echo
    echo "Current User:"
    echo "$USER_NAME"
    echo
    echo "Current Directory:"
    echo "$CURRENT_DIR"
    echo
    echo "Current Date:"
    echo "$CURRENT_DATE"
    echo
    echo "Current Shell:"
    echo "$CURRENT_SHELL"
    echo
    echo "Hostname:"
    echo "$HOST_NAME"
    echo
    echo "Linux Distribution:"
    echo "$DISTRO"
    echo
    echo "Number of Files in Current Directory:"
    echo "$FILE_COUNT"
    echo
    echo "Current Directory Permissions:"
    echo "$DIR_PERMS"
    echo
    echo "Disk Usage:"
    echo "$DISK_USAGE"
    echo
    echo "Memory Usage:"
    echo "$MEM_USAGE"
    echo
    echo "================================="
    echo "End"
    echo "================================="
}

# ---------- Show the report on screen ----------
print_report

# ---------- Bonus 3: Save the report to Reports/system_report.txt ----------
mkdir -p Reports
print_report > Reports/system_report.txt
echo
echo "Report saved to: Reports/system_report.txt"
echo

# ---------- Bonus 2: Check if a directory exists ----------
echo -n "Enter a directory name to check: "
read DIR_NAME

if [ -d "$DIR_NAME" ]; then
    echo "Directory Exists."
else
    echo "Directory Not Found."
fi
echo

# ---------- Bonus 4: Menu using case ----------
while true; do
    echo "=========== MENU ==========="
    echo "1. Show Current User"
    echo "2. Show Current Date"
    echo "3. Show Directory Permissions"
    echo "4. Show Disk Usage"
    echo "5. Exit"
    echo "============================"
    echo -n "Choose an option [1-5]: "
    read CHOICE
    echo

    case $CHOICE in
        1)
            echo "Current User: $(whoami)"
            ;;
        2)
            echo "Current Date: $(date)"
            ;;
        3)
            echo "Directory Permissions:"
            ls -ld .
            ;;
        4)
            echo "Disk Usage:"
            df -h
            ;;
        5)
            echo "Goodbye, $NAME!"
            break
            ;;
        *)
            echo "Invalid option, please choose between 1 and 5."
            ;;
    esac
    echo
done
