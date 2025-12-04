#!/usr/bin/env bash
set -Eeuo pipefail

echo "=== Citrix + CAC Diagnostics ==="

echo "
[1] Checking pcscd status..."
systemctl is-active pcscd || echo "pcscd NOT running!"

echo "
[2] Checking CAC reader..."
if pcsc_scan -n >/dev/null 2>&1; then
    echo "CAC reader detected."
else
    echo "WARNING: pcsc_scan failed. Reader not found?"
fi

echo "
[3] Checking OpenSC PKCS#11 module..."
if [ -f /usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so ]; then
    echo "OpenSC PKCS#11 module found."
else
    echo "ERROR: opensc-pkcs11.so missing!"
fi

echo "
[4] Checking Citrix wfica binary..."
if [ -f /opt/Citrix/ICAClient/wfica ]; then
    echo "Citrix wfica present."
else
    echo "ERROR: Citrix Workspace not installed correctly."
fi

echo "
[5] Checking Citrix PKCS#11 link..."
if [ -f /opt/Citrix/ICAClient/keystore/cacerts/opensc-pkcs11.so ]; then
    echo "PKCS#11 link OK."
else
    echo "ERROR: PKCS#11 not linked into Citrix keystore."
fi

echo "
[6] Checking DoD certs in Citrix keystore..."
ls /opt/Citrix/ICAClient/keystore/cacerts/*.crt 2>/dev/null || echo "No DoD certs present!"

echo "
[7] Checking ICA launcher..."
if [ -f /usr/share/applications/wfica.desktop ]; then
    echo "wfica.desktop launcher OK."
else
    echo "ERROR: wfica.desktop missing."
fi

echo "
[8] Checking MIME association for ICA files..."
handler=$(xdg-mime query default application/x-ica || true)
echo "ICA handler: $handler"
[[ "$handler" == "wfica.desktop" ]] || echo "WARNING: ICA handler NOT set to wfica.desktop"

echo "
=== Diagnostics complete ==="
