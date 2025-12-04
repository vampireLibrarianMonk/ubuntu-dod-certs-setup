# DoD CAC + Citrix Workspace App (Ubuntu)  
Fully Working Guide for Ubuntu 22.04+ with CAC Smartcard Login

This guide provides a **fully repeatable, reliable setup** for:
- Citrix Workspace App for Linux (`icaclient_25.xx_xx.deb`)
- DoD CAC authentication
- DoD Root & Intermediate Certificate installation
- Firefox non-Snap integration
- ICA file association
- Full Citrix diagnostics

This README assumes:
- You already installed **Firefox (non-Snap)**  
- You already installed **CAC middleware (pcscd + OpenSC)**  
- You already installed **DoD certificates**  
- You have **Citrix .deb installer**  

---

## 📦 1. Install Citrix Workspace App

Place the `.deb` file into your Downloads folder and run:

```bash
cd ~/Downloads
sudo dpkg -i icaclient_25*.deb
sudo apt --fix-broken install -y
```

Verify:

```bash
/opt/Citrix/ICAClient/wfica -version
```

---

## 🔐 2. Enable CAC Smartcard Support

### Start smartcard service:

```bash
sudo systemctl enable --now pcscd
```

### Verify CAC is detected:

```bash
pcsc_scan
```

Expected:
- Card reader detected  
- CAC ATR displayed  

### Ensure OpenSC is installed:

```bash
sudo apt install -y opensc opensc-pkcs11
```

---

## 📑 3. Link PKCS#11 Module for Citrix CAC

Citrix uses a dedicated keystore location. Link OpenSC into it:

```bash
sudo ln -sf /usr/lib/x86_64-linux-gnu/pkcs11/opensc-pkcs11.so \
  /opt/Citrix/ICAClient/keystore/cacerts/opensc-pkcs11.so
```

---

## 🔏 4. Install DoD Certificates into Citrix Trust Store

Copy previously installed DoD certs:

```bash
sudo cp /usr/local/share/ca-certificates/dod/*.crt \
  /opt/Citrix/ICAClient/keystore/cacerts/
```

Rebuild Citrix trust store:

```bash
sudo /opt/Citrix/ICAClient/util/ctx_rehash
```

---

## 🖥️ 5. Fix .ica File Association

Create Citrix launcher:

```bash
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
```

Permissions:

```bash
sudo chmod 644 /usr/share/applications/wfica.desktop
sudo update-desktop-database
```

Register MIME:

```bash
xdg-mime default wfica.desktop application/x-ica
```

Test:

```bash
xdg-mime query default application/x-ica
```

Should output:

```
wfica.desktop
```

---

## 🌐 6. Configure Firefox to Open ICA Files

Open Firefox → `about:preferences` → Applications  
Search for **ICA**  
Set to **Use Citrix Workspace**  

---

## 🧪 7. Full Citrix CAC Test

1. Insert CAC  
2. Open Firefox  
3. Log into your DoD Citrix portal  
4. Choose **PIV Authentication**  
5. Launch any VDI/Desktop/App  
6. `.ica` file downloads and auto-opens  
7. You receive a CAC PIN prompt  
8. Citrix workspace session loads  

Result = Fully working DoD CAC Citrix environment.

---

# 🛠️ Diagnostics Script

The included script (`citrix_diagnostics.sh`) checks:

- pcscd running  
- CAC detected  
- PKCS#11 module present  
- Citrix keystore configuration  
- DoD cert install  
- ICA launcher presence  
- MIME association validity  

Run:

```bash
bash citrix_diagnostics.sh
```

---

# 🚀 Installation Script

The included script (`citrix_install.sh`) performs:

- Citrix installation (from .deb)  
- CAC keystore linking  
- DoD cert installation to ICA store  
- ICA launcher creation  
- MIME association setup  

Run:

```bash
bash citrix_install.sh
```

---

# ✔ Support

This README is designed to make DoD CAC + Citrix on Ubuntu **consistent**, **repeatable**, and **fully compliant**.

