# DevNav OS — Development Environment Setup Guide

- Milestone: OS-M01
- Last updated: 2026-12-03
- Host OS: Ubuntu 26.04 LTS
- Host Architecture: x86-64
- Target Architecture: ARMv7-A

## 1. Infrastructure Requirements

| Component | Recommended |
|---|---|
| CPU | 4 vCPU |
| RAM | 8 GB |
| Storage | 75 GB |
| Swap | 4 GiB |
| Network | SSH access |
| Operating System | Ubuntu Server 26.04 LTS |

The development environment is independent of the cloud provider.

## 2. Initial System Configuration

Connect to the server through SSH using the assigned non-root account.

```bash
sudo hostnamectl set-hostname devnav
sudo timedatectl set-timezone Asia/Seoul

sudo apt update
sudo apt upgrade
```

## 3. Swap Configuration

Check the existing swap configuration and root filesystem type.

```bash
swapon --show
findmnt -no FSTYPE /
```

On a fresh ext4 installation without an existing swap file:

```bash
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

Add the following entry to `/etc/fstab` if it does not already exist.

```text
/swapfile none swap sw 0 0
```

Verify the configuration.

```bash
free -h
swapon --show
```

## 4. Host Development Tools

```bash
sudo apt install -y \
    build-essential \
    git \
    curl \
    wget \
    ca-certificates \
    file \
    tree \
    vim \
    tmux \
    htop \
    pkg-config \
    unzip \
    xz-utils
```

## 5. ARM Cross Toolchain

```bash
sudo apt install --no-install-recommends \
    gcc-arm-none-eabi \
    binutils-arm-none-eabi
```

Target configuration:

| Option | Value |
|---|---|
| Target Triple | arm-none-eabi |
| Architecture | ARMv7-A |
| CPU Tuning | Cortex-A9 |
| Instruction Set | A32 |
| Floating-point ABI | Soft Float |

Compiler architecture flags:

```text
-march=armv7-a
-mtune=cortex-a9
-marm
-mfloat-abi=soft
```

## 6. QEMU and GDB

```bash
sudo apt install --no-install-recommends \
    qemu-system-arm \
    gdb-multiarch
```

Verify the target platform.

```bash
qemu-system-arm -machine help | grep vexpress-a9
qemu-system-arm -cpu help | grep cortex-a9
qemu-system-arm -accel help
```

## 7. Server Security

Configure SSH authentication, firewall rules, and Fail2Ban according to `security.md`.

Verify SSH connectivity before restarting the server.

## 8. Git Repository

Configure GitHub SSH authentication using a dedicated SSH key. Do not reuse or distribute private keys.

Clone the existing repository into a new or empty workspace.

```bash
git clone \
    git@github.com:SuperVingo/Dev_Nav.git \
    ~/devnav

cd ~/devnav
```

For an existing workspace, fetch and inspect the repository instead of cloning over existing files.

## 9. Remote Development

Install Visual Studio Code and the Remote - SSH extension on the client computer.

Configure the SSH host using the server address, username, and SSH port.

Open `/home/ubuntu/devnav` through the remote connection.

Recommended extensions:

- C/C++
- Makefile Tools
- Hex Editor

## 10. Environment Verification

```bash
arm-none-eabi-gcc -dumpmachine
arm-none-eabi-gcc --version
arm-none-eabi-ld --version
qemu-system-arm --version
gdb-multiarch --version
make --version
git --version
```

## 11. Integration Test

```bash
cd ~/devnav
make clean
make -j4
make inspect
make disasm
make run
```

Use the QEMU monitor to verify the expected CPU register values.

For remote debugging, use two terminals.

Terminal 1:

```bash
make debug
```

Terminal 2:

```bash
make gdb
```

Verify breakpoints, instruction stepping, register access, and memory access.

## 12. Version Management

Record the installed package versions in `development-environment.md`.

Package versions installed from Ubuntu repositories may change over time. Exact toolchain reproduction requires preserving the corresponding package versions or versioned toolchain distributions.

System security updates should remain enabled.

## 13. Completion Criteria

- ARM cross-compilation succeeds.
- ARM ELF and raw binary generation succeeds.
- QEMU vexpress-a9 execution succeeds.
- GDB remote debugging succeeds.
- Git repository access succeeds.
- Server security configuration is verified.
- Required services and swap remain available after reboot.


---


```text
PRETTY_NAME="Ubuntu 26.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04.1 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=resolute
LOGO=ubuntu-logo
7.0.0-44-generic
x86_64

===== Toolchain Versions =====
gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0
arm-none-eabi-gcc (15:14.2.rel1-1) 14.2.1 20241119
GNU ld (2.45.50.20251209-1ubuntu1+23build1) 2.45.50.20251209
QEMU emulator version 10.2.1 (Debian 1:10.2.1+ds-1ubuntu3.3)
GNU gdb (Ubuntu 17.1-2ubuntu1) 17.1
GNU Make 4.4.1
git version 2.53.0

===== Package Versions =====
binutils-arm-none-eabi	2.45.50.20251209-1ubuntu1+23build1
build-essential	12.12ubuntu2.26.04.2
gcc-arm-none-eabi	15:14.2.rel1-1
gdb-multiarch	17.1-2ubuntu1
git	1:2.53.0-1ubuntu1.2
make	4.4.1-3
qemu-system-arm	1:10.2.1+ds-1ubuntu3.3
```
