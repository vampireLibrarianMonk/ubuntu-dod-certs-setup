#!/usr/bin/env bash
set -Eeuo pipefail

echo "[1/7] Ensuring pcscd is running..."
sudo systemctl enable --now pcscd

echo "[2/7] Installing OpenSC..."
sudo apt install -y opensc opensc-pkcs11

echo "[3/7] Installing Citrix Workspace .deb (if not installed)..."
if ! command -v /opt/Citrix/ICAClient/wfica >/dev/null 2>&1; then
    if compgen -G "$HOME/Downloads/icaclient_25*.deb" > /dev/null; then
        sudo dpkg -i ~/Downloads/icaclient_25*.deb || sudo apt --fix-broken install -y
    else
        echo "ERROR: No icaclient_25*.deb file found in ~/Downloads"
        exit 1
    fi
fi

echo "[4/7] Linking PKCS#11 CAC module into Citrix keystore..."
sudo ln -sf /usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so \
    /opt/Citrix/ICAClient/keystore/cacerts/opensc-pkcs11.so

echo "[5/7] Installing DoD certificates into Citrix keystore..."
if ls /usr/local/share/ca-certificates/dod/*.crt >/dev/null 2>&1; then
    sudo cp /usr/local/share/ca-certificates/dod/*.crt \
        /opt/Citrix/ICAClient/keystore/cacerts/
else
    echo "WARNING: No DoD certificates found at /usr/local/share/ca-certificates/dod"
fi

echo "[6/7] Updating Citrix certificate hashes..."
sudo /opt/Citrix/ICAClient/util/ctx_rehash

echo "[7/7] Creating ICA launcher..."
sudo tee /usr/share/applications/wfica.desktop > /dev/null << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Citrix Workspace
Comment=Citrix ICA Client
Exec=/opt/Citrix/ICAClient/wfica %f
TryExec=/opt/Citrix/ICAClient/wfica
Icon=/opt/Citrix/ICAClient/icons/receiver.png
Terminal=false
Categories=Network;RemoteAccess;
MimeType=application/x-ica;
EOF

sudo chmod 644 /usr/share/applications/wfica.desktop
sudo update-desktop-database
xdg-mime default wfica.desktop application/x-ica

echo "✓ Citrix installation and CAC configuration complete."
echo "Login to your Citrix portal using Firefox and launch a desktop to test."
