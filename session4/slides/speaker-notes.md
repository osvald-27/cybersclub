The slides of the CyberSecurity

First we need to understand the ecosystem:

DIFFERENT STAGES OF CYBERSECURITY

In cybersecurity, "stages" are organized differently depending on whether you are looking at overall risk management, handling an active breach, or how an attacker operates. Here are the three main frameworks used across the industry:

1. THE NIST CYBERSECURITY FRAMEWORK (OVERALL DEFENSE)
The NIST Cybersecurity Framework (CSF) 2.0 outlines six continuous functions for managing security risk across an organization.

- Govern: Establish the organization's security strategy, policies, roles, and risk expectations.
- Identify: Catalog hardware, software, data, and suppliers to understand where risks exist.
- Protect: Put safeguards in place, such as access controls, encryption, and employee training.
- Detect: Monitor networks and logs continuously to spot unusual behavior or potential breaches.
- Respond: Take immediate action to contain and minimize the damage once a threat is found.
- Recover: Restore affected systems and data, and update defenses based on what happened.

2. THE INCIDENT RESPONSE & RECOVERY LIFECYCLE (HANDLING A BREACH)
When a security incident occurs, teams follow a step-by-step response and recovery workflow, commonly organized into six stages:

1. Preparation: Build a response team, write playbooks, set up monitoring tools, and maintain offline backups.
2. Detection and Analysis: Investigate alerts and system logs to confirm whether an attack is real and assess its scope.
3. Containment: Isolate infected devices and block compromised accounts so the threat cannot spread.
4. Eradication: Remove malware, delete unauthorized accounts, and patch the vulnerabilities the attacker used.
5. Recovery: Restore systems from clean backups and monitor them closely as normal operations resume.
6. Post-Incident Activity: Review how the breach happened and update security controls to prevent a repeat.

3. OFFENSIVE & ETHICAL HACKING STAGES (PENETRATION TESTING)
When ethical hackers conduct a full penetration test, they follow seven standard phases (based on the Penetration Testing Execution Standard):

1. Pre-Engagement Interactions: Define the scope, rules of engagement, goals, and legal permissions with the client before testing begins.
2. Intelligence Gathering: Collect public and technical information about the target, such as domains, IP addresses, and employee details.
3. Threat Modeling: Analyze the gathered data to identify high-value assets and map out the most likely attack paths.
4. Vulnerability Analysis: Scan and probe systems to discover open ports, misconfigurations, and exploitable security flaws.
5. Exploitation: Actively bypass security controls and exploit vulnerabilities to gain unauthorized access to the system.
6. Post-Exploitation: Assess the potential damage by escalating privileges, moving laterally across the network, and checking access to sensitive data.
7. Reporting: Document all findings, security risks, proof of impact, and step-by-step remediation advice for the organization.

---

TECHNOLOGY CATEGORIES IN ETHICAL HACKING

1. Web & APIs: Websites, login portals, e-commerce platforms, and backend APIs.
2. Networks & Infrastructure: Corporate networks, firewalls, routers, servers, and Active Directory.
3. Wireless & Radio: Wi-Fi networks, Bluetooth devices, RFID keycards, and NFC systems.
4. Mobile Devices: Android and iOS apps, local app storage, and mobile operating systems.
5. Cloud Environments: AWS, Azure, Google Cloud setups, storage buckets, and Kubernetes containers.
6. IoT & Hardware: Smart home devices, security cameras, routers, and physical circuit boards.
7. Vehicles & Industrial Systems: Modern car networks (CAN bus), smart grids, and factory control systems.
8. Desktop Software: Compiled Windows, macOS, and Linux programs.

LEGAL PRACTICE PLATFORMS:
- Labs: TryHackMe, Hack The Box, PortSwigger Web Security Academy
- Bug Bounties: HackerOne, Bugcrowd

---

THE 4 TECHNICAL LAYERS OF HACKING (TARGETS)

1. Application & System Software
- Covers: Web apps, APIs, mobile apps, desktop programs, AI models, databases, containers, and cloud services.
- Focus: Logic flaws, broken authentication, misconfigurations, and injection attacks.

2. Operating System (OS) & Kernel
- Covers: Windows, Linux, macOS, Android, and iOS OS.
- Focus: Unpatched vulnerabilities (N-days), privilege escalation, driver bugs, and kernel exploits.

3. Network & Wireless
- Covers: Wired networks, routers, firewalls, Wi-Fi, Bluetooth, and RFID/NFC.
- Focus: Traffic interception (MITM), DNS/ARP rerouting, Denial of Service (DoS), and signal spoofing.

4. Hardware & Firmware
- Covers: Circuit boards (UART/JTAG), malicious peripherals (BadUSB), IoT devices, vehicles, and industrial controllers.
- Focus: Firmware extraction, physical port tampering, and side-channel attacks.

---

CROSS-LAYER TECHNIQUES (APPLIED TO ANY LAYER ABOVE)

- Binary Exploitation: Corrupting memory (buffer overflows, use-after-free) in compiled apps, OS kernels, or firmware.
- Data Malformation & Fuzzing: Sending unexpected inputs to break parsers (e.g., SSH fuzzing, SQL injection, AI prompt injection).

---

OUR CLUB'S OFFENSIVE TRACK (RCE FOCUS)

MISSION:
Master offensive security across Applications, Networks, and Operating Systems—focusing primarily on Layer 1 and Layer 3—using binary exploitation and data fuzzing to achieve Remote Code Execution (RCE).

CORE TARGET LAYERS FOR OUR SESSIONS:

1. Layer 1: Application & System Software (Primary Focus)
- Targets: Web apps, APIs, databases, and network-facing services (HTTP, SSH, SMB).
- RCE Vectors: Command injection, unsafe deserialization, file upload bypasses, and memory corruption in server daemons.

2. Layer 3: Network & Wireless (Primary Focus)
- Targets: Local networks, routers, protocols, and Wi-Fi traffic.
- Core Skills: Reconnaissance (Nmap), traffic sniffing (Wireshark), MITM interception, ARP/DNS traffic rerouting, and DoS fundamentals.

3. Layer 2: OS & Kernel (Secondary Focus - Post-Exploitation)
- Targets: Linux and Windows operating systems.
- Core Skills: Exploiting unpatched OS vulnerabilities (N-days) and local privilege escalation (turning low-level RCE into root/SYSTEM access).

HOW WE APPLY OUR TECHNIQUES:
- Data Malformation & Fuzzing: Using automated fuzzers and malformed payloads to crash parsers, bypass filters, and trigger remote execution.
- Binary Exploitation: Analyzing compiled network services to exploit stack/heap overflows and hijack control flow for reverse shells.

CLUB RULES & LAB ENVIRONMENT:
- Strictly authorized practice only (local VMs, Docker containers, Capture The Flag challenges, and isolated club lab networks).











HOW SYSTEMS WORK (AND WHERE WE BREAK THEM): THE "EMES" WALKTHROUGH

To understand how to hack a system, let us understand how systems work using the OSI model.

Now it would be impractical to tell how it works without an example. This example is a simple messaging system I built in C called Emes. So what will happen is let's imagine a higher-level version of it implemented with a Backend in Node.js, a Frontend in React, and a PostgreSQL database.

Now I understand you first-years especially are probably like "come on", this is for the programming club! And you are right-ish—but let's see what happens so we can know where to make things potentially go wrong.

So we have code written in a folder Emes/
We have:
- frontend/ (runs on port 3000)
- backend/ (runs on port 8000)
- database/ (runs on port 5432)

In that order (I'll say why later).

When we go to the terminal and say perhaps `node server.js`, what really happened from typing that till you are able to log in to an account in the database from a frontend login page using backend logic?

Where I'll start is from the basics: Hardware.

---

PART 1: HARDWARE, INTERRUPTS & HOW THE DRIVER KNOWS WHAT DEVICE IS TALKING

Hardware is what actually does work and runs all of this, so it is obvious. What hardware is—to best abstract it for the context of cybersecurity—is that we pass in an input action and it gives some output voltage (input devices), or it is passed an input voltage and it does a particular physical action (output devices).

Now the computer only cares about two things when working with humans: input and output. And the minimum requirement for that is a keyboard and a screen.

First, how does the CPU even know you touched a device? Hardware Interrupts.
The CPU doesn't sit around constantly asking the keyboard "did you get pressed yet? did you get pressed yet?" That would waste massive processing power. Instead, when an input device has data, it sends an electrical signal (an IRQ - Interrupt Request) to the interrupt controller. The CPU immediately pauses whatever it is doing, saves its current state, runs a specific piece of kernel code called an Interrupt Handler to grab the data, and then goes right back to what it was doing.

Now, here is the real question: For an old serial port, it makes sense how the OS knows what is talking because the port is dedicated. But for USB or Bluetooth—where one wire or one wireless chip handles keyboards, mice, flash drives, and headphones all at the same time—how does the driver get the signal first and know "this is a keyboard" and not a mouse?

It happens in two stages: Enumeration (Handshake) and Protocol Routing:

1. USB Routing (Host Controller -> USB Core -> HID Driver):
   - When you first plug in a USB device, before you ever press a key, the USB Host Controller (the xHCI chip on your motherboard) detects a voltage change and triggers an interrupt.
   - The kernel's USB Core driver immediately runs a handshake called "Enumeration." It assigns the device a unique USB Address (say, Device #3) and asks for its Device and Interface Descriptors.
   
   you can actually see these descriptors using `lsusb`
   ╭─ ~/Proj/School/FET/Level_400/cybersclub/session4/read_input ▓▒░    ░▒▓ ✔ ─╮
╰─ lsusb                                                                     ─╯
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 001 Device 002: ID 8087:8008 Intel Corp. Integrated Rate Matching Hub
Bus 002 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 002 Device 002: ID 8087:8000 Intel Corp. Integrated Rate Matching Hub
Bus 003 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 003 Device 002: ID 138a:003f Validity Sensors, Inc. VFS495 Fingerprint Reader
Bus 003 Device 003: ID 05c8:0369 Cheng Uei Precision Industry Co., Ltd (Foxlink) HP HD Webcam
Bus 003 Device 004: ID 0a5c:21f1 Broadcom Corp. HP Portable Bumble Bee
Bus 004 Device 001: ID 1d6b:0003 Linux Foundation 3.0 root hub

╭─ ~/Proj/School/FET/Level_400/cybersclub/session4/read_input ▓▒░    ░▒▓ ✔ ─╮
╰─  

The bus is to tell se which host controller it is connected to, the Device tells us the enumeration number. id VendorID, Product ID
   
   - Inside that descriptor, the device reports its Class Code: `Class 0x03` (Human Interface Device - HID), plus a Report Descriptor that explicitly defines the byte layout ("Byte 0 is modifier keys, Byte 2 is key scancode" vs "Byte 0 is mouse buttons, Byte 1 is X movement").
   - Based on `Class 0x03`, the USB Core binds that specific USB Address and Endpoint to the `usbhid` driver. Later, when you press a key, the xHCI controller fires an interrupt saying "Data arrived from Address #3, Endpoint 1." The USB Core checks its routing table, sees Address #3 belongs to `usbhid`, and hands it straight to the HID subsystem—which already knows from the Report Descriptor to route it to `/dev/input/event0` (keyboard) instead of `/dev/input/event1` (mouse).
   - [HACKING HOOK - Layer 4 BadUSB]: Because the OS blindly trusts whatever Class Code and Report Descriptor a USB device claims during Enumeration, a malicious flash drive (like a Rubber Ducky) can lie, claim `Class 0x03` (Keyboard), and start firing fake keystroke interrupts the second you plug it in.

2. Bluetooth Routing (Radio -> HCI -> L2CAP -> HIDP -> Input Subsystem):
   - Bluetooth is even wilder because it's raw radio waves hitting your Bluetooth chip (HCI - Host Controller Interface).
   - When the Bluetooth radio receives a wireless frame, the HCI chip fires a hardware interrupt (over USB or PCIe) to the kernel's Bluetooth Core driver (`btusb`).
   - Inside that raw wireless packet are stacked protocol headers. First, the driver checks the ACL (Asynchronous Connection-Less) connection handle to see which paired MAC address sent it.
   - Next, it peels back the L2CAP (Logical Link Control and Adaptation Protocol) header—think of L2CAP like network ports for Bluetooth. It checks the PSM (Protocol/Service Multiplexer) number:
     - PSM `0x0011` is HID Control, and PSM `0x0013` is HID Interrupt (used for keyboards/mice).
     - (If it were audio headphones, it would be PSM `0x0019` for AVDTP and route to the audio subsystem instead).
   - Because it sees PSM `0x0013`, the Bluetooth stack hands the payload up to the kernel's `hidp` (HID Profile) module. During pairing, the device already sent its SDP (Service Discovery Protocol) record defining its HID Report Descriptor, so `hidp` immediately knows whether those bytes are keystrokes or mouse coordinates and injects them into the exact same Kernel Input Subsystem (`/dev/input/eventX`) as a wired device.
   - [HACKING HOOK - Layer 3/4 Wireless]: Attackers can spoof Bluetooth MAC addresses or exploit unencrypted/weakly paired HID channels (like BlueBorne or Keystroke Injection flaws) to inject raw L2CAP `0x0013` frames straight into the target's `hidp` driver over the air.

---

PART 2: THE KEYBOARD FLOW (FROM HARDWARE TO STDIN)

Now that the driver has routed the signal to the right input handler, let's trace what happens when you type `node server.js`:

1. Physical Keyboard (Hardware): When you press a key, the microprocessor and physical wiring of the keyboard generate a USB HID scancode.
2. Kernel Event Handler (`/dev/input/eventX`): That scancode travels via the USB or Bluetooth interrupt through the Host Controller and HID driver, which creates a standardized `struct input_event` inside `/dev/input/eventX`.
   - [HACKING HOOK - Layer 2/4]: Right here, if someone has `sudo` (root) privileges, a C program can call `ioctl(fd, EVIOCGRAB, 1)` to exclusively grab those raw events—reading your keystrokes as a keylogger and even blocking them from ever reaching your desktop.
3. Display Server / Console Driver: Under normal OS routing, the event goes to the Display Server or console driver, which applies your keyboard layout (like QWERTY) and modifiers (so `Shift + a` becomes `'A'`).
4. Terminal Emulator & PTY Buffer: That translated character is passed to your terminal emulator and written into a pseudo-terminal (PTY) buffer.
5. `stdin` (File Descriptor 0): Depending on whether the terminal is line-buffered (waiting for you to hit Enter) or in `termios` raw mode, that character finally lands in `stdin` (File Descriptor 0), where your shell or C apps read it using `read()` or `fgets()`.

╭─ ~/Proj/School/FET/Level_400/cybersclub/session4/read_input ▓▒░    ░▒▓ ✔ ─╮
╰─ cat read_mouse.c                                                          ─╯
#include <stdio.h>
#include <stdint.h>
#include <fcntl.h>
#include <unistd.h>

int main(void) {
    const char *device = "/dev/input/mice";
    int fd = open(device, O_RDONLY);
    if (fd < 0) {
        perror("Failed to open /dev/input/mice (try running with sudo)");
        return 1;
    }

    printf("Listening to %s... Move or click your mouse (Ctrl+C to quit)\n", device);

    uint8_t packet[3];
    while (1) {
        /* Read one 3-byte mouse packet */
        ssize_t bytes = read(fd, packet, sizeof(packet));
        if (bytes < 3) {
            perror("Read error");
            break;
        }

        /* Byte 0 holds button states in the lowest 3 bits */
        int left   = packet[0] & 0x01;
        int right  = (packet[0] & 0x02) >> 1;
        int middle = (packet[0] & 0x04) >> 2;

        /* Bytes 1 and 2 are signed 8-bit relative movements */
        int8_t dx = (int8_t)packet[1];
        int8_t dy = (int8_t)packet[2];

        printf("Buttons [L:%d M:%d R:%d] | Move dX:%4d  dY:%4d\n",
               left, middle, right, dx, dy);
    }

    close(fd);
    return 0;
}
╭─ ~/Proj/S/FET/Level_400/cybersclub/session4/read_input ▓▒░   ░▒▓ ✔  20s ─╮
╰─ cat read_keyboard.c                                                       ─╯
#include <stdio.h>
#include <unistd.h>
#include <termios.h>

int main(void) {
    struct termios orig, raw;

    /* 1. Save current terminal settings */
    tcgetattr(STDIN_FILENO, &orig);
    raw = orig;

    /* 2. Disable canonical mode (Enter-key wait) and automatic echo */
    raw.c_lflag &= ~(ICANON | ECHO);
    tcsetattr(STDIN_FILENO, TCSANOW, &raw);

    printf("Listening to stdin... Press any key ('q' to quit)\n");

    char c;
    while (read(STDIN_FILENO, &c, 1) == 1) {
        if (c == 'q') break;

        printf("Key char: '%c' | ASCII code: %d\n",
               (c >= 32 && c <= 126) ? c : ' ', (unsigned char)c);
    }

    /* 3. Restore original terminal settings before exiting */
    tcsetattr(STDIN_FILENO, TCSANOW, &orig);
    return 0;
}


---

PART 3: THE MOUSE FLOW (HOW CLICKS WORK)

The mouse is a bit more complex, so let's trace it too because it shows how GUI apps and terminal apps handle input differently:

1. Physical Mouse (Hardware): Its optical sensor and physical switches generate a USB HID packet whenever you move or click it.
2. Kernel Input Driver: This triggers a USB or Bluetooth interrupt, gets routed via its HID Report Descriptor to the kernel input driver, which exposes `/dev/input/mice` and `/dev/input/eventX`.
   - [HACKING HOOK - Layer 2]: Just like the keyboard, a raw C program running with `sudo` can call `open()` directly on `/dev/input/mice` and read raw 3-byte packets (`dX` movement, `dY` movement, and button states) straight from the hardware stream.
3. Display Server (Wayland / X11): Under normal OS routing, the driver passes the movement to the Display Server (Wayland or X11), which moves the cursor on your screen and calculates which window is sitting under the pointer.
4. Where the click goes next splits into two paths:
   - Path A (Standard Desktop App): If you click on a browser or GUI editor, the Display Server drops a click event directly into that GUI App's Event Queue. `stdin` is never touched.
   - Path B (Terminal App with Mouse Tracking): If you are inside a terminal running an interactive tool like `htop` or `vim` that sent the `\033[?1000h` escape sequence, the Terminal Emulator catches the click and converts it into a text escape code, injecting those characters straight into `stdin` (File Descriptor 0) so the app reads your mouse click as text.

---

PART 4: STARTING EMES (PROCESSES & PORTS)

Now you hit Enter on `node server.js` (after starting PostgreSQL on 5432, Node on 8000, and React on 3000).
Why that order? Because the backend needs the database socket alive before it can connect to it, and the frontend needs the backend API listening before it can send login requests.

When you press Enter, your shell asks the OS kernel to load the Node.js binary into RAM as a running process, and Node asks the OS to open a network socket and bind to Port 8000.

---

PART 5: LOGGING IN THROUGH THE OSI MODEL

Now you open your browser (GUI app), go to `http://localhost:3000`, type your Emes credentials, and click Login. Here is how that request travels from React (Port 3000) to Node.js (Port 8000) down the OSI Model:

- Layer 7 (Application): React builds an HTTP POST request containing your JSON payload (`{"username": "...", "password": "..."}`).
- Layer 6 (Presentation): Data is encoded (UTF-8). If this is over HTTPS, TLS encrypts the data here so nobody on the wire can read it.
- Layer 5 (Session): Manages the connection state and session tokens/cookies.


please we will first make a full stack app 3 layers from this

╭─ ~/Emes  main ▓▒░                                            ░▒▓ ✔  4s ─╮
╰─ #!/usr/bin/env bash                                                       ─╯

# Target directory (defaults to current directory if none is provided)
TARGET_DIR="${1:-.}"

# Find all files, excluding hidden files/folders like .git
find "$TARGET_DIR" -type f -not -path '*/.*' | sort | while IFS= read -r filepath; do
    echo "========================================"
    echo "Directory : $(dirname "$filepath")"
    echo "File Name : $(basename "$filepath")"
    echo "Full Path : $filepath"
    echo "----------------------------------------"
    cat "$filepath"
    echo -e "\n"
done

========================================
Directory : ./config
File Name : config.c
Full Path : ./config/config.c
----------------------------------------
/*
 * config/config.c  –  parse emes.conf
 *
 * Format:  KEY=VALUE  (lines starting with # are comments)
 *
 * Why a config file and not CLI flags only?
 *   The spec says config is resolved BEFORE the interactive console opens.
 *   A file makes it easy to ship the same binary to another machine and just
 *   edit one text file to match that machine's setup – no recompile needed.
 *
 *   The PORT value can still be overridden at the command line
 *   (./emes_peer <port>) – handy for running several peers on one
 *   machine (e.g. WSL2) without juggling multiple config files.
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "config.h"

/* ---------- helpers ---------- */
static char *trim(char *s) {
    while (*s == ' ' || *s == '\t') s++;
    char *e = s + strlen(s) - 1;
    while (e > s && (*e == ' ' || *e == '\t' || *e == '\r' || *e == '\n')) *e-- = '\0';
    return s;
}

/* ---------- public API ---------- */

int config_load(EamesConfig *cfg, const char *path) {
    /* Safe defaults – the system works even with no config file */
    cfg->protocol = PROTO_TCP;
    cfg->crypto   = CRYPTO_AES;
    cfg->port     = 6000;

    FILE *f = fopen(path, "r");
    if (!f) {
        fprintf(stderr, "[config] '%s' not found – using defaults\n", path);
        return 0;
    }

    char line[MAX_LINE_LEN];
    while (fgets(line, sizeof(line), f)) {
        char *l = trim(line);
        if (*l == '#' || *l == '\0') continue;  /* skip comments / blanks */

        char key[64] = {0}, val[64] = {0};
        if (sscanf(l, "%63[^=]=%63s", key, val) != 2) continue;

        char *k = trim(key);
        char *v = trim(val);

        if      (strcmp(k, "PROTOCOL") == 0) cfg->protocol = strcmp(v, "UDP") == 0 ? PROTO_UDP : PROTO_TCP;
        else if (strcmp(k, "CRYPTO")   == 0) cfg->crypto   = strcmp(v, "RSA") == 0 ? CRYPTO_RSA : CRYPTO_AES;
        else if (strcmp(k, "PORT")     == 0) cfg->port     = atoi(v);
        /* Legacy keys from the old client/server split – still honoured so
         * an old emes.conf doesn't silently fall back to the default port. */
        else if (strcmp(k, "SERVER_PORT") == 0 && cfg->port == 6000) cfg->port = atoi(v);
    }
    fclose(f);
    return 1;
}

const char *protocol_str(Protocol p) { return p == PROTO_TCP ? "TCP" : "UDP"; }
const char *crypto_str(CryptoType c) { return c == CRYPTO_AES ? "AES-128-CBC" : "RSA"; }

void config_print(const EamesConfig *cfg) {
    printf("[config] Protocol : %s\n", protocol_str(cfg->protocol));
    printf("[config] Crypto   : %s\n", crypto_str(cfg->crypto));
    printf("[config] Port     : %d\n", cfg->port);
}


========================================
Directory : ./config
File Name : config.h
Full Path : ./config/config.h
----------------------------------------
/*
 * config/config.h  –  Emes configuration loader
 *
 * Reads emes.conf before any socket or crypto code runs.
 * Think of this as the "settings panel" that every other module
 * consults to know what protocol, cipher, and port to use.
 *
 * NOTE on the peer model:
 *   Emes no longer has a "server" and a "client" – every node is a
 *   PEER.  Each peer LISTENS on its own PORT (for inbound connections)
 *   and can also CONNECT OUT to any other peer's <ip>:<port> from its
 *   interactive CLI.  This means two peers can run on the SAME machine
 *   (e.g. two WSL2 terminals both on 127.0.0.1) as long as they use
 *   different ports – exactly the setup needed for local testing.
 */
#ifndef CONFIG_H
#define CONFIG_H

#define CONFIG_FILE  "emes.conf"
#define MAX_LINE_LEN 256

/* ---- Transport protocol ---- */
typedef enum {
    PROTO_TCP = 0,
    PROTO_UDP = 1
} Protocol;

/* ---- Cryptographic algorithm ---- */
typedef enum {
    CRYPTO_AES = 0,   /* Symmetric  – same key on both ends   */
    CRYPTO_RSA = 1    /* Asymmetric – public/private key pair  */
} CryptoType;

/* ---- Flat config struct ---- */
typedef struct {
    Protocol   protocol;
    CryptoType crypto;
    int        port;       /* port THIS peer listens on for inbound connections */
} EamesConfig;

int         config_load(EamesConfig *cfg, const char *path);
void        config_print(const EamesConfig *cfg);
const char *protocol_str(Protocol p);
const char *crypto_str(CryptoType c);

#endif /* CONFIG_H */


========================================
Directory : ./cons
File Name : constraints.c
Full Path : ./cons/constraints.c
----------------------------------------
/*
 * cons/constraints.c  –  connection rules enforcement
 *
 * Networking analogy: think of this module as the firewall/ACL layer that
 * sits between the raw socket and the actual message handler.
 * Every connection has to clear customs here first.
 */
#include <stdio.h>
#include <string.h>
#include <arpa/inet.h>
#include <ifaddrs.h>          /* getifaddrs – enumerate local interfaces */
#include <netinet/in.h>
#include "constraints.h"

/* Global connection table */
ConnEntry g_connections[MAX_CONNECTIONS];
int       g_conn_count = 0;

/* ================================================================
 *  con_is_local_ip
 *
 *  Uses getifaddrs() to walk every network interface on this machine
 *  (eth0, wlan0, lo, docker0, eth0 inside WSL2, …) and compare each
 *  one's IPv4 address against the candidate.
 *
 *  Why: on a LAN, 192.168.1.5 might be "this machine" even though it's
 *  not the loopback address.  String comparison against "127.0.0.1"
 *  alone would miss that case.
 * ================================================================ */
int con_is_local_ip(const char *ip) {
    /* Loopback always counts as "local" */
    if (strcmp(ip, "127.0.0.1") == 0 ||
        strcmp(ip, "::1")       == 0 ||
        strcmp(ip, "localhost") == 0) return 1;

    struct ifaddrs *ifap = NULL, *ifa;
    if (getifaddrs(&ifap) != 0) return 0;   /* can't enumerate -> assume not local */

    int found = 0;
    for (ifa = ifap; ifa; ifa = ifa->ifa_next) {
        if (!ifa->ifa_addr || ifa->ifa_addr->sa_family != AF_INET) continue;

        char addr[INET_ADDRSTRLEN] = {0};
        inet_ntop(AF_INET,
                  &((struct sockaddr_in *)ifa->ifa_addr)->sin_addr,
                  addr, sizeof(addr));

        if (strcmp(addr, ip) == 0) { found = 1; break; }
    }
    freeifaddrs(ifap);
    return found;
}

/* ================================================================
 *  con_is_self
 *
 *  A peer is "itself" only if BOTH the IP refers to this machine AND
 *  the port is the exact port this peer is currently listening on.
 *
 *  This is the key change from the old client/server design: same-IP
 *  is no longer enough to reject a connection, because two peers
 *  running on the SAME machine (127.0.0.1) but different ports are a
 *  perfectly valid pair to test against each other.
 * ================================================================ */
int con_is_self(const char *ip, int port, int own_port) {
    return port == own_port && con_is_local_ip(ip);
}

/* ================================================================
 *  con_protocol_match
 *
 *  The connecting peer announces which protocol it was configured for
 *  in the handshake.  If it doesn't match ours, we drop immediately –
 *  there's no point trying to exchange data using incompatible framing.
 * ================================================================ */
int con_protocol_match(Protocol peer_proto, Protocol our_proto) {
    return peer_proto == our_proto;
}

/* ================================================================
 *  Connection table
 *
 *  Simple fixed-size array.  In production you'd use a hash table
 *  keyed by fd, but a flat scan is perfectly readable for 32 entries.
 * ================================================================ */
int con_add_connection(const char *ip, int port, int fd) {
    for (int i = 0; i < MAX_CONNECTIONS; i++) {
        if (!g_connections[i].active) {
            strncpy(g_connections[i].ip, ip, sizeof(g_connections[i].ip) - 1);
            g_connections[i].ip[sizeof(g_connections[i].ip) - 1] = '\0';
            g_connections[i].port   = port;
            g_connections[i].fd     = fd;
            g_connections[i].active = 1;
            g_conn_count++;
            return i;
        }
    }
    return -1; /* table full */
}

void con_remove_connection(int fd) {
    for (int i = 0; i < MAX_CONNECTIONS; i++) {
        if (g_connections[i].active && g_connections[i].fd == fd) {
            g_connections[i].active = 0;
            g_conn_count--;
            return;
        }
    }
}

int con_count_active(void) { return g_conn_count; }

void con_list_connections(void) {
    if (g_conn_count == 0) { printf("[con] No active connections.\n"); return; }
    printf("[con] Active connections (%d / %d):\n", g_conn_count, MAX_CONNECTIONS);
    for (int i = 0; i < MAX_CONNECTIONS; i++) {
        if (g_connections[i].active)
            printf("  [%2d]  fd=%-3d  %s:%d\n",
                   i, g_connections[i].fd,
                   g_connections[i].ip,
                   g_connections[i].port);
    }
}


========================================
Directory : ./cons
File Name : constraints.h
Full Path : ./cons/constraints.h
----------------------------------------
/*
 * cons/constraints.h  –  Emes connection constraints
 *
 * This module is the gatekeeper.  Every connection (inbound or
 * outbound) passes through here before it joins the connection table.
 *
 * Rules enforced:
 *   1. Maximum simultaneous connections (MAX_CONNECTIONS).
 *   2. A peer cannot connect to ITSELF – i.e. the exact <ip>:<port> it
 *      is currently listening on.  This is checked by IP *and* port,
 *      not IP alone, so two peers on the SAME machine (same IP,
 *      different ports) are perfectly free to connect to each other.
 *      That's what makes single-host (e.g. WSL2) testing possible.
 *   3. Protocol handshake mismatch → hard drop.
 */
#ifndef CONSTRAINTS_H
#define CONSTRAINTS_H

#include "../config/config.h"

#define MAX_CONNECTIONS 32

/* ---- Active connection record ---- */
typedef struct {
    char ip[64];
    int  port;
    int  fd;
    int  active;   /* 1 = slot in use */
} ConnEntry;

extern ConnEntry g_connections[MAX_CONNECTIONS];
extern int       g_conn_count;

/* Returns 1 if 'ip' belongs to one of our own network interfaces
 * (including loopback / 127.0.0.1 / ::1 / "localhost"). */
int con_is_local_ip(const char *ip);

/* Returns 1 if connecting to <ip>:<port> would mean connecting to
 * THIS peer's own listening socket (same machine AND same port). */
int con_is_self(const char *ip, int port, int own_port);

/* Returns 1 if the two protocol values match */
int con_protocol_match(Protocol client_proto, Protocol server_proto);

/* Connection table management */
int  con_add_connection(const char *ip, int port, int fd);
void con_remove_connection(int fd);
int  con_count_active(void);
void con_list_connections(void);

#endif /* CONSTRAINTS_H */


========================================
Directory : ./crypto/aes
File Name : aes.c
Full Path : ./crypto/aes/aes.c
----------------------------------------
/*
 * crypto/aes/aes.c  –  Full AES-128 implementation (educational)
 *
 * Every function is commented to explain WHAT it does and WHY it exists
 * in the cipher.  Not constant-time – do not use in production.
 *
 * Reference: FIPS 197 (the official AES spec, free from NIST).
 */
#include <string.h>
#include "aes.h"

/* ================================================================
 *  S-box  (forward substitution table)
 *
 *  Replaces each byte with a non-linear substitute from a fixed table.
 *  "Non-linear" is the key word: it breaks algebraic patterns that
 *  an attacker could exploit if we just used XOR everywhere.
 *
 *  The S-box is derived from the multiplicative inverse in GF(2^8)
 *  followed by an affine transform – but for implementation purposes
 *  we just hard-code the lookup table.
 * ================================================================ */
static const uint8_t sbox[256] = {
    0x63,0x7c,0x77,0x7b,0xf2,0x6b,0x6f,0xc5,0x30,0x01,0x67,0x2b,0xfe,0xd7,0xab,0x76,
    0xca,0x82,0xc9,0x7d,0xfa,0x59,0x47,0xf0,0xad,0xd4,0xa2,0xaf,0x9c,0xa4,0x72,0xc0,
    0xb7,0xfd,0x93,0x26,0x36,0x3f,0xf7,0xcc,0x34,0xa5,0xe5,0xf1,0x71,0xd8,0x31,0x15,
    0x04,0xc7,0x23,0xc3,0x18,0x96,0x05,0x9a,0x07,0x12,0x80,0xe2,0xeb,0x27,0xb2,0x75,
    0x09,0x83,0x2c,0x1a,0x1b,0x6e,0x5a,0xa0,0x52,0x3b,0xd6,0xb3,0x29,0xe3,0x2f,0x84,
    0x53,0xd1,0x00,0xed,0x20,0xfc,0xb1,0x5b,0x6a,0xcb,0xbe,0x39,0x4a,0x4c,0x58,0xcf,
    0xd0,0xef,0xaa,0xfb,0x43,0x4d,0x33,0x85,0x45,0xf9,0x02,0x7f,0x50,0x3c,0x9f,0xa8,
    0x51,0xa3,0x40,0x8f,0x92,0x9d,0x38,0xf5,0xbc,0xb6,0xda,0x21,0x10,0xff,0xf3,0xd2,
    0xcd,0x0c,0x13,0xec,0x5f,0x97,0x44,0x17,0xc4,0xa7,0x7e,0x3d,0x64,0x5d,0x19,0x73,
    0x60,0x81,0x4f,0xdc,0x22,0x2a,0x90,0x88,0x46,0xee,0xb8,0x14,0xde,0x5e,0x0b,0xdb,
    0xe0,0x32,0x3a,0x0a,0x49,0x06,0x24,0x5c,0xc2,0xd3,0xac,0x62,0x91,0x95,0xe4,0x79,
    0xe7,0xc8,0x37,0x6d,0x8d,0xd5,0x4e,0xa9,0x6c,0x56,0xf4,0xea,0x65,0x7a,0xae,0x08,
    0xba,0x78,0x25,0x2e,0x1c,0xa6,0xb4,0xc6,0xe8,0xdd,0x74,0x1f,0x4b,0xbd,0x8b,0x8a,
    0x70,0x3e,0xb5,0x66,0x48,0x03,0xf6,0x0e,0x61,0x35,0x57,0xb9,0x86,0xc1,0x1d,0x9e,
    0xe1,0xf8,0x98,0x11,0x69,0xd9,0x8e,0x94,0x9b,0x1e,0x87,0xe9,0xce,0x55,0x28,0xdf,
    0x8c,0xa1,0x89,0x0d,0xbf,0xe6,0x42,0x68,0x41,0x99,0x2d,0x0f,0xb0,0x54,0xbb,0x16
};

/* Inverse S-box for decryption */
static const uint8_t inv_sbox[256] = {
    0x52,0x09,0x6a,0xd5,0x30,0x36,0xa5,0x38,0xbf,0x40,0xa3,0x9e,0x81,0xf3,0xd7,0xfb,
    0x7c,0xe3,0x39,0x82,0x9b,0x2f,0xff,0x87,0x34,0x8e,0x43,0x44,0xc4,0xde,0xe9,0xcb,
    0x54,0x7b,0x94,0x32,0xa6,0xc2,0x23,0x3d,0xee,0x4c,0x95,0x0b,0x42,0xfa,0xc3,0x4e,
    0x08,0x2e,0xa1,0x66,0x28,0xd9,0x24,0xb2,0x76,0x5b,0xa2,0x49,0x6d,0x8b,0xd1,0x25,
    0x72,0xf8,0xf6,0x64,0x86,0x68,0x98,0x16,0xd4,0xa4,0x5c,0xcc,0x5d,0x65,0xb6,0x92,
    0x6c,0x70,0x48,0x50,0xfd,0xed,0xb9,0xda,0x5e,0x15,0x46,0x57,0xa7,0x8d,0x9d,0x84,
    0x90,0xd8,0xab,0x00,0x8c,0xbc,0xd3,0x0a,0xf7,0xe4,0x58,0x05,0xb8,0xb3,0x45,0x06,
    0xd0,0x2c,0x1e,0x8f,0xca,0x3f,0x0f,0x02,0xc1,0xaf,0xbd,0x03,0x01,0x13,0x8a,0x6b,
    0x3a,0x91,0x11,0x41,0x4f,0x67,0xdc,0xea,0x97,0xf2,0xcf,0xce,0xf0,0xb4,0xe6,0x73,
    0x96,0xac,0x74,0x22,0xe7,0xad,0x35,0x85,0xe2,0xf9,0x37,0xe8,0x1c,0x75,0xdf,0x6e,
    0x47,0xf1,0x1a,0x71,0x1d,0x29,0xc5,0x89,0x6f,0xb7,0x62,0x0e,0xaa,0x18,0xbe,0x1b,
    0xfc,0x56,0x3e,0x4b,0xc6,0xd2,0x79,0x20,0x9a,0xdb,0xc0,0xfe,0x78,0xcd,0x5a,0xf4,
    0x1f,0xdd,0xa8,0x33,0x88,0x07,0xc7,0x31,0xb1,0x12,0x10,0x59,0x27,0x80,0xec,0x5f,
    0x60,0x51,0x7f,0xa9,0x19,0xb5,0x4a,0x0d,0x2d,0xe5,0x7a,0x9f,0x93,0xc9,0x9c,0xef,
    0xa0,0xe0,0x3b,0x4d,0xae,0x2a,0xf5,0xb0,0xc8,0xeb,0xbb,0x3c,0x83,0x53,0x99,0x61,
    0x17,0x2b,0x04,0x7e,0xba,0x77,0xd6,0x26,0xe1,0x69,0x14,0x63,0x55,0x21,0x0c,0x7d
};

/* Round constants for key schedule */
static const uint8_t rcon[11] = {
    0x00,0x01,0x02,0x04,0x08,0x10,0x20,0x40,0x80,0x1b,0x36
};

/* ================================================================
 *  GF(2^8) arithmetic  –  the math inside MixColumns
 *
 *  AES lives in a "Galois Field" where addition is XOR and
 *  multiplication wraps around modulo the irreducible polynomial
 *  x^8 + x^4 + x^3 + x + 1  (binary: 0x11b).
 *
 *  xtime(a) = a * 2 in GF(2^8):
 *    shift left by 1; if bit-7 was set, XOR with 0x1b to reduce.
 *
 *  gmul(a,b) = a * b in GF(2^8) via "Russian peasant" method:
 *    accumulate partial products while doubling a and halving b.
 * ================================================================ */
static inline uint8_t xtime(uint8_t a) {
    return (a & 0x80) ? ((uint8_t)((a << 1) ^ 0x1b)) : (uint8_t)(a << 1);
}

static inline uint8_t gmul(uint8_t a, uint8_t b) {
    uint8_t p = 0;
    for (int i = 0; i < 8; i++) {
        if (b & 1) p ^= a;
        b >>= 1;
        a = xtime(a);
    }
    return p;
}

/* ================================================================
 *  Key Expansion (KeySchedule)
 *
 *  From one 16-byte master key we derive 11 round keys (each 16 bytes).
 *  The state is a 4-column × 4-row byte grid stored as
 *  round_keys[round][row][col].
 *
 *  Each new word w[i]:
 *    if i % 4 == 0:  w[i] = w[i-4] ^ SubWord(RotWord(w[i-1])) ^ Rcon[i/4]
 *    else:           w[i] = w[i-4] ^ w[i-1]
 * ================================================================ */
void aes_init(AES_CTX *ctx, const uint8_t key[AES_KEY_SIZE]) {
    /* Round key 0 = the master key itself (column-major layout) */
    for (int col = 0; col < 4; col++)
        for (int row = 0; row < 4; row++)
            ctx->round_keys[0][row][col] = key[col * 4 + row];

    for (int r = 1; r <= AES_ROUNDS; r++) {
        /* Step 1: take the last column of the previous round key */
        uint8_t tmp[4];
        for (int row = 0; row < 4; row++)
            tmp[row] = ctx->round_keys[r-1][row][3];

        /* Step 2: RotWord – rotate left by one byte: [a,b,c,d]→[b,c,d,a] */
        uint8_t t = tmp[0];
        tmp[0] = tmp[1]; tmp[1] = tmp[2]; tmp[2] = tmp[3]; tmp[3] = t;

        /* Step 3: SubWord – pass each byte through the S-box */
        for (int row = 0; row < 4; row++) tmp[row] = sbox[tmp[row]];

        /* Step 4: XOR with the round constant (only affects first byte) */
        tmp[0] ^= rcon[r];

        /* Step 5: first column = previous round's first column ^ tmp */
        for (int row = 0; row < 4; row++)
            ctx->round_keys[r][row][0] = ctx->round_keys[r-1][row][0] ^ tmp[row];

        /* Step 6: remaining columns – XOR new previous with old same */
        for (int col = 1; col < 4; col++)
            for (int row = 0; row < 4; row++)
                ctx->round_keys[r][row][col] =
                    ctx->round_keys[r-1][row][col] ^ ctx->round_keys[r][row][col-1];
    }
}

/* ================================================================
 *  The four round operations
 * ================================================================ */

/*
 * SubBytes – non-linear substitution.
 * Every byte in the 4x4 state is replaced by its S-box entry.
 * This is what makes AES hard to attack algebraically.
 */
static void sub_bytes(uint8_t s[4][4]) {
    for (int r = 0; r < 4; r++)
        for (int c = 0; c < 4; c++)
            s[r][c] = sbox[s[r][c]];
}
static void inv_sub_bytes(uint8_t s[4][4]) {
    for (int r = 0; r < 4; r++)
        for (int c = 0; c < 4; c++)
            s[r][c] = inv_sbox[s[r][c]];
}

/*
 * ShiftRows – diffusion across rows.
 * Row 0: no shift   Row 1: ←1   Row 2: ←2   Row 3: ←3
 * Ensures no column stays "local" after MixColumns.
 */
static void shift_rows(uint8_t s[4][4]) {
    uint8_t t;
    /* Row 1: one left */
    t=s[1][0]; s[1][0]=s[1][1]; s[1][1]=s[1][2]; s[1][2]=s[1][3]; s[1][3]=t;
    /* Row 2: two left (swap pairs) */
    t=s[2][0]; s[2][0]=s[2][2]; s[2][2]=t;
    t=s[2][1]; s[2][1]=s[2][3]; s[2][3]=t;
    /* Row 3: three left = one right */
    t=s[3][3]; s[3][3]=s[3][2]; s[3][2]=s[3][1]; s[3][1]=s[3][0]; s[3][0]=t;
}
static void inv_shift_rows(uint8_t s[4][4]) {
    uint8_t t;
    t=s[1][3]; s[1][3]=s[1][2]; s[1][2]=s[1][1]; s[1][1]=s[1][0]; s[1][0]=t;
    t=s[2][0]; s[2][0]=s[2][2]; s[2][2]=t;
    t=s[2][1]; s[2][1]=s[2][3]; s[2][3]=t;
    t=s[3][0]; s[3][0]=s[3][1]; s[3][1]=s[3][2]; s[3][2]=s[3][3]; s[3][3]=t;
}

/*
 * MixColumns – diffusion within each column.
 * Treats each column as a polynomial over GF(2^8) and multiplies
 * by a fixed matrix.  After this step, every output byte depends on
 * every input byte in that column.
 *
 *  [ 2 3 1 1 ]   [ s0 ]
 *  [ 1 2 3 1 ] × [ s1 ]   (multiplication in GF(2^8))
 *  [ 1 1 2 3 ]   [ s2 ]
 *  [ 3 1 1 2 ]   [ s3 ]
 */
static void mix_columns(uint8_t s[4][4]) {
    for (int c = 0; c < 4; c++) {
        uint8_t a=s[0][c], b=s[1][c], cc=s[2][c], d=s[3][c];
        s[0][c] = gmul(a,2)^gmul(b,3)^cc^d;
        s[1][c] = a^gmul(b,2)^gmul(cc,3)^d;
        s[2][c] = a^b^gmul(cc,2)^gmul(d,3);
        s[3][c] = gmul(a,3)^b^cc^gmul(d,2);
    }
}
static void inv_mix_columns(uint8_t s[4][4]) {
    for (int c = 0; c < 4; c++) {
        uint8_t a=s[0][c], b=s[1][c], cc=s[2][c], d=s[3][c];
        s[0][c] = gmul(a,0x0e)^gmul(b,0x0b)^gmul(cc,0x0d)^gmul(d,0x09);
        s[1][c] = gmul(a,0x09)^gmul(b,0x0e)^gmul(cc,0x0b)^gmul(d,0x0d);
        s[2][c] = gmul(a,0x0d)^gmul(b,0x09)^gmul(cc,0x0e)^gmul(d,0x0b);
        s[3][c] = gmul(a,0x0b)^gmul(b,0x0d)^gmul(cc,0x09)^gmul(d,0x0e);
    }
}

/*
 * AddRoundKey – XOR the state with the current round key.
 * XOR is its own inverse, so the same operation decrypts.
 */
static void add_round_key(uint8_t s[4][4], const uint8_t rk[4][4]) {
    for (int r = 0; r < 4; r++)
        for (int c = 0; c < 4; c++)
            s[r][c] ^= rk[r][c];
}

/* ================================================================
 *  Block-level encrypt / decrypt
 * ================================================================ */
void aes_encrypt_block(const AES_CTX *ctx, uint8_t block[AES_BLOCK_SIZE]) {
    uint8_t s[4][4];
    /* Load block into column-major state: state[row][col] = block[col*4+row] */
    for (int col = 0; col < 4; col++)
        for (int row = 0; row < 4; row++)
            s[row][col] = block[col * 4 + row];

    add_round_key(s, ctx->round_keys[0]);

    for (int round = 1; round < AES_ROUNDS; round++) {
        sub_bytes(s);
        shift_rows(s);
        mix_columns(s);
        add_round_key(s, ctx->round_keys[round]);
    }
    /* Final round skips MixColumns */
    sub_bytes(s);
    shift_rows(s);
    add_round_key(s, ctx->round_keys[AES_ROUNDS]);

    for (int col = 0; col < 4; col++)
        for (int row = 0; row < 4; row++)
            block[col * 4 + row] = s[row][col];
}

void aes_decrypt_block(const AES_CTX *ctx, uint8_t block[AES_BLOCK_SIZE]) {
    uint8_t s[4][4];
    for (int col = 0; col < 4; col++)
        for (int row = 0; row < 4; row++)
            s[row][col] = block[col * 4 + row];

    add_round_key(s, ctx->round_keys[AES_ROUNDS]);

    for (int round = AES_ROUNDS - 1; round >= 1; round--) {
        inv_shift_rows(s);
        inv_sub_bytes(s);
        add_round_key(s, ctx->round_keys[round]);
        inv_mix_columns(s);
    }
    inv_shift_rows(s);
    inv_sub_bytes(s);
    add_round_key(s, ctx->round_keys[0]);

    for (int col = 0; col < 4; col++)
        for (int row = 0; row < 4; row++)
            block[col * 4 + row] = s[row][col];
}

/* ================================================================
 *  CBC Mode
 *
 *  Problem with raw block encryption (ECB mode):
 *    identical plaintext blocks → identical ciphertext blocks.
 *    An attacker can detect repeated patterns even without breaking AES.
 *
 *  CBC solution: XOR each plaintext block with the PREVIOUS ciphertext
 *  block before encrypting.  The very first block XORs with the IV
 *  (Initialization Vector), which should be random and unique per message.
 *
 *  Encrypt:  C[i] = AES_enc(P[i] XOR C[i-1])   C[-1] = IV
 *  Decrypt:  P[i] = AES_dec(C[i]) XOR C[i-1]    C[-1] = IV
 * ================================================================ */
void aes_cbc_encrypt(const AES_CTX *ctx, uint8_t iv[AES_BLOCK_SIZE],
                     const uint8_t *in, uint8_t *out, size_t len) {
    uint8_t prev[AES_BLOCK_SIZE];
    memcpy(prev, iv, AES_BLOCK_SIZE);

    for (size_t i = 0; i < len; i += AES_BLOCK_SIZE) {
        uint8_t tmp[AES_BLOCK_SIZE];
        for (int j = 0; j < AES_BLOCK_SIZE; j++)
            tmp[j] = in[i + j] ^ prev[j];          /* XOR with previous */
        aes_encrypt_block(ctx, tmp);
        memcpy(out + i, tmp, AES_BLOCK_SIZE);
        memcpy(prev, tmp, AES_BLOCK_SIZE);           /* remember this ciphertext */
    }
    memcpy(iv, prev, AES_BLOCK_SIZE);               /* update IV for continuation */
}

void aes_cbc_decrypt(const AES_CTX *ctx, uint8_t iv[AES_BLOCK_SIZE],
                     const uint8_t *in, uint8_t *out, size_t len) {
    uint8_t prev[AES_BLOCK_SIZE];
    memcpy(prev, iv, AES_BLOCK_SIZE);

    for (size_t i = 0; i < len; i += AES_BLOCK_SIZE) {
        uint8_t tmp[AES_BLOCK_SIZE];
        memcpy(tmp, in + i, AES_BLOCK_SIZE);
        aes_decrypt_block(ctx, tmp);
        for (int j = 0; j < AES_BLOCK_SIZE; j++)
            out[i + j] = tmp[j] ^ prev[j];
        memcpy(prev, in + i, AES_BLOCK_SIZE);
    }
    memcpy(iv, prev, AES_BLOCK_SIZE);
}

/* ================================================================
 *  PKCS#7 Padding
 *
 *  AES requires input length to be a multiple of 16.
 *  PKCS#7: append N bytes each with the value N, where
 *    N = 16 - (len % 16).   If already aligned, append 16 bytes of 0x10.
 *
 *  Example: "Hello" (5 bytes) → "Hello\x0b\x0b\x0b\x0b\x0b\x0b\x0b\x0b\x0b\x0b\x0b"
 *  Unpadding: read the last byte, strip that many bytes.
 * ================================================================ */
size_t aes_pkcs7_pad(const uint8_t *in, size_t inlen,
                     uint8_t *out, size_t outmax) {
    uint8_t pad = (uint8_t)(16 - (inlen % 16));
    size_t  outlen = inlen + pad;
    if (outlen > outmax) return 0;
    memcpy(out, in, inlen);
    for (size_t i = inlen; i < outlen; i++) out[i] = pad;
    return outlen;
}

size_t aes_pkcs7_unpad(const uint8_t *in, size_t inlen, uint8_t *out) {
    if (inlen == 0 || inlen % AES_BLOCK_SIZE != 0) return 0;
    uint8_t pad = in[inlen - 1];
    if (pad == 0 || pad > 16) return 0;
    /* Verify all padding bytes are correct */
    for (size_t i = inlen - pad; i < inlen; i++)
        if (in[i] != pad) return 0;
    size_t outlen = inlen - pad;
    memcpy(out, in, outlen);
    out[outlen] = '\0';
    return outlen;
}


========================================
Directory : ./crypto/aes
File Name : aes.h
Full Path : ./crypto/aes/aes.h
----------------------------------------
/*
 * crypto/aes/aes.h  –  AES-128 in CBC mode
 *
 * AES (Advanced Encryption Standard) is a SYMMETRIC cipher:
 * the same 16-byte key encrypts AND decrypts.
 *
 * Mental model
 * ────────────
 *   Plaintext block (16 bytes)
 *       │
 *       ▼
 *   ┌──────────┐
 *   │ Round 0  │  AddRoundKey  (XOR with key)
 *   ├──────────┤
 *   │ Round 1  │  SubBytes → ShiftRows → MixColumns → AddRoundKey
 *   │   ...    │  (repeated 9 times)
 *   ├──────────┤
 *   │ Round 10 │  SubBytes → ShiftRows → AddRoundKey  (no MixColumns)
 *   └──────────┘
 *       │
 *       ▼
 *   Ciphertext block (16 bytes)
 *
 * CBC (Cipher Block Chaining) chains blocks so identical plaintext
 * blocks produce different ciphertext – prevents pattern leakage.
 */
#ifndef AES_H
#define AES_H

#include <stdint.h>
#include <stddef.h>

#define AES_KEY_SIZE   16   /* 128 bits */
#define AES_BLOCK_SIZE 16   /* 128 bits */
#define AES_ROUNDS     10

typedef struct {
    uint8_t round_keys[11][4][4];  /* 11 round keys, each a 4×4 byte grid */
} AES_CTX;

/* Derive 11 round keys from the 16-byte master key */
void aes_init(AES_CTX *ctx, const uint8_t key[AES_KEY_SIZE]);

/* Single-block encrypt / decrypt (in-place) */
void aes_encrypt_block(const AES_CTX *ctx, uint8_t block[AES_BLOCK_SIZE]);
void aes_decrypt_block(const AES_CTX *ctx, uint8_t block[AES_BLOCK_SIZE]);

/* CBC mode – len must be a multiple of AES_BLOCK_SIZE */
void aes_cbc_encrypt(const AES_CTX *ctx, uint8_t iv[AES_BLOCK_SIZE],
                     const uint8_t *in, uint8_t *out, size_t len);
void aes_cbc_decrypt(const AES_CTX *ctx, uint8_t iv[AES_BLOCK_SIZE],
                     const uint8_t *in, uint8_t *out, size_t len);

/* PKCS#7 padding helpers */
size_t aes_pkcs7_pad  (const uint8_t *in, size_t inlen,
                        uint8_t *out, size_t outmax);
size_t aes_pkcs7_unpad(const uint8_t *in, size_t inlen, uint8_t *out);

#endif /* AES_H */


========================================
Directory : ./crypto/authentication
File Name : README.md
Full Path : ./crypto/authentication/README.md
----------------------------------------
# crypto/authentication/  –  Authentication (TODO)

## The Problem
Encryption hides the message content, but it doesn't prove **who sent it**.
Authentication answers: "Did this message really come from who I think it did,
and was it tampered with in transit?"

## What Goes Here

### HMAC (Hash-based Message Authentication Code)
Attach a tag to every message: `tag = HMAC-SHA256(key, message)`.
The receiver recomputes the tag; if it doesn't match, the message was altered.
Unlike a plain hash, HMAC requires knowledge of the key to forge.

### Digital Signatures (RSA)
- **Sign**:   sig = hash(message)^d  mod n    ← private key
- **Verify**: check if sig^e mod n == hash(message)  ← public key
Anyone can verify; only the key holder can sign.
Used in TLS certificates, code signing, email (DKIM).

### Challenge-Response Authentication
Server sends a random nonce.  Client signs it with its private key.
Server verifies.  Prevents replay attacks (each session is unique).

### Certificate-based Authentication (simplified X.509)
A trusted CA (Certificate Authority) signs a public key and an identity.
This binds "I am server at 192.168.1.5" to a specific key.
Prevents man-in-the-middle attacks on Diffie-Hellman.

## Files to Create
- `hmac.h / .c`            – HMAC construction over SHA-256
- `digital_sig.h / .c`     – RSA signature sign/verify
- `challenge_resp.h / .c`  – nonce-based challenge/response


========================================
Directory : ./crypto
File Name : crypto.c
Full Path : ./crypto/crypto.c
----------------------------------------
/*
 * crypto/crypto.c  –  dispatch layer between AES and RSA
 *
 * Key design decision: each call to crypto_encrypt/decrypt resets the AES IV
 * to a known base value.  In production you'd send a random IV alongside each
 * message; for now the fixed IV keeps the demo simple without changing the
 * learning value of watching ciphertext appear and disappear.
 */
#include <stdio.h>
#include <string.h>
#include "crypto.h"

/*
 * Default AES-128 key and IV.
 * In a real system these are negotiated via Diffie-Hellman or RSA key exchange
 * – that is exactly what crypto/key_distribution/ will implement.
 *
 * Key:  the standard FIPS-197 test vector key (recognisable in research papers)
 * IV:   sequential bytes 0x00..0x0f
 */
static const uint8_t DEFAULT_KEY[16] = {
    0x2b,0x7e,0x15,0x16, 0x28,0xae,0xd2,0xa6,
    0xab,0xf7,0x15,0x88, 0x09,0xcf,0x4f,0x3c
};
static const uint8_t DEFAULT_IV[16] = {
    0x00,0x01,0x02,0x03, 0x04,0x05,0x06,0x07,
    0x08,0x09,0x0a,0x0b, 0x0c,0x0d,0x0e,0x0f
};

/* ---- pretty-print a byte array as hex ---- */
static void print_hex(const char *label, const uint8_t *data, size_t len) {
    printf("[crypto] %-10s : ", label);
    for (size_t i = 0; i < len; i++) printf("%02x", data[i]);
    printf("\n");
}

/* ================================================================
 *  crypto_init
 * ================================================================ */
void crypto_init(CryptoCtx *ctx, CryptoType type, uint64_t seed) {
    ctx->type = type;

    if (type == CRYPTO_AES) {
        memcpy(ctx->aes_key, DEFAULT_KEY, 16);
        memcpy(ctx->aes_iv,  DEFAULT_IV,  16);
        aes_init(&ctx->aes_ctx, ctx->aes_key);
        printf("[crypto] AES-128-CBC ready.\n");
        print_hex("Key", ctx->aes_key, 16);
        print_hex("IV",  ctx->aes_iv,  16);
    } else {
        printf("[crypto] Generating RSA key pair ...\n");
        rsa_keygen(&ctx->rsa_pub, &ctx->rsa_priv, seed);
        rsa_print_keys(&ctx->rsa_pub, &ctx->rsa_priv);
    }
}

/* ================================================================
 *  crypto_encrypt
 * ================================================================ */
size_t crypto_encrypt(CryptoCtx *ctx,
                      const uint8_t *in,  size_t inlen,
                      uint8_t       *out, size_t outmax) {
    if (ctx->type == CRYPTO_AES) {
        static uint8_t padded[CRYPTO_MAX_CIPHER];
        size_t padlen = aes_pkcs7_pad(in, inlen, padded, sizeof(padded));
        if (padlen == 0 || padlen > outmax) return 0;

        /* Reset to base IV so both sides produce the same result */
        uint8_t iv[16];
        memcpy(iv, ctx->aes_iv, 16);
        aes_cbc_encrypt(&ctx->aes_ctx, iv, padded, out, padlen);
        return padlen;

    } else {
        /* RSA: each byte → one uint64_t (8 bytes on the wire) */
        size_t out_bytes = inlen * sizeof(uint64_t);
        if (out_bytes > outmax) return 0;
        rsa_encrypt_msg(&ctx->rsa_pub, in, inlen, (uint64_t *)out);
        return out_bytes;
    }
}

/* ================================================================
 *  crypto_decrypt
 * ================================================================ */
size_t crypto_decrypt(CryptoCtx *ctx,
                      const uint8_t *in,  size_t inlen,
                      uint8_t       *out, size_t outmax) {
    if (ctx->type == CRYPTO_AES) {
        if (inlen == 0 || inlen % AES_BLOCK_SIZE != 0 || inlen > outmax + 16) return 0;
        static uint8_t tmp[CRYPTO_MAX_CIPHER];
        uint8_t iv[16];
        memcpy(iv, ctx->aes_iv, 16);
        aes_cbc_decrypt(&ctx->aes_ctx, iv, in, tmp, inlen);
        return aes_pkcs7_unpad(tmp, inlen, out);

    } else {
        if (inlen % sizeof(uint64_t) != 0) return 0;
        size_t count = inlen / sizeof(uint64_t);
        if (count > outmax) return 0;
        rsa_decrypt_msg(&ctx->rsa_priv, (const uint64_t *)in, count, out);
        return count;
    }
}

/* ================================================================
 *  crypto_print_keys
 * ================================================================ */
void crypto_print_keys(const CryptoCtx *ctx) {
    if (ctx->type == CRYPTO_AES) {
        print_hex("AES Key", ctx->aes_key, 16);
        print_hex("AES IV",  ctx->aes_iv,  16);
    } else {
        rsa_print_keys(&ctx->rsa_pub, &ctx->rsa_priv);
    }
}


========================================
Directory : ./crypto
File Name : crypto.h
Full Path : ./crypto/crypto.h
----------------------------------------
/*
 * crypto/crypto.h  –  Unified cryptographic interface for Emes
 *
 * The rest of the system (server, client) only sees THIS header.
 * It doesn't need to know whether AES or RSA is active – it just
 * calls crypto_encrypt() / crypto_decrypt() and the right cipher runs.
 *
 * This is the "Strategy" design pattern applied to cryptography.
 */
#ifndef CRYPTO_H
#define CRYPTO_H

#include <stdint.h>
#include <stddef.h>
#include "aes/aes.h"
#include "rsa/rsa.h"
#include "../config/config.h"

#define CRYPTO_MAX_PLAIN  4096
#define CRYPTO_MAX_CIPHER (CRYPTO_MAX_PLAIN * 8 + 16)   /* RSA expands 8×; AES adds ≤16 */

typedef struct {
    CryptoType   type;

    /* AES-128 CBC state */
    AES_CTX      aes_ctx;
    uint8_t      aes_key[16];
    uint8_t      aes_iv[16];   /* reset to this base IV before each message */

    /* RSA state */
    RSA_PubKey   rsa_pub;
    RSA_PrivKey  rsa_priv;
} CryptoCtx;

/*
 * Initialise context based on type.
 * seed = 0 → time-based seed for RSA key generation.
 */
void crypto_init(CryptoCtx *ctx, CryptoType type, uint64_t seed);

/*
 * Encrypt plaintext → ciphertext.
 * Returns bytes written to out, or 0 on error.
 *   AES: out = PKCS7-padded CBC ciphertext (same length structure as input)
 *   RSA: out = raw uint64_t values cast to bytes (8× input length)
 */
size_t crypto_encrypt(CryptoCtx *ctx,
                      const uint8_t *in,  size_t inlen,
                      uint8_t       *out, size_t outmax);

/*
 * Decrypt ciphertext → plaintext.
 * Returns plaintext length, or 0 on error.
 */
size_t crypto_decrypt(CryptoCtx *ctx,
                      const uint8_t *in,  size_t inlen,
                      uint8_t       *out, size_t outmax);

void crypto_print_keys(const CryptoCtx *ctx);

#endif /* CRYPTO_H */


========================================
Directory : ./crypto/diffie_hellman
File Name : README.md
Full Path : ./crypto/diffie_hellman/README.md
----------------------------------------
# crypto/diffie_hellman/  –  Diffie-Hellman Key Exchange (TODO)

## The Magic of Diffie-Hellman
Two parties agree on a shared secret over a **completely public channel**
without ever sending the secret.  Published by Whitfield Diffie and Martin
Hellman in 1976 – one of the most important ideas in all of computer science.

## The Colour Analogy (before the math)
```
  1. Alice and Bob agree on a PUBLIC colour: yellow
  2. Alice picks a SECRET colour: red    → mixes → orange  → sends orange to Bob
  3. Bob   picks a SECRET colour: blue   → mixes → green   → sends green to Alice
  4. Alice mixes her red    with Bob's green  → brown (olive)
  5. Bob   mixes his  blue  with Alice's orange → brown (olive)
  6. Eve intercepted orange and green but cannot un-mix them.
```

## The Math
```c
// Public parameters (agreed in advance, sent in plaintext)
uint64_t p = 23;   // a large prime
uint64_t g = 5;    // a primitive root of p

// Alice
uint64_t a = 6;                  // Alice's private key (secret)
uint64_t A = mod_pow(g, a, p);   // A = 5^6 mod 23 = 8  (sent to Bob)

// Bob
uint64_t b = 15;                 // Bob's private key (secret)
uint64_t B = mod_pow(g, b, p);   // B = 5^15 mod 23 = 19  (sent to Alice)

// Shared secret
uint64_t s_alice = mod_pow(B, a, p);  // 19^6  mod 23 = 2
uint64_t s_bob   = mod_pow(A, b, p);  // 8^15  mod 23 = 2  ← same!
```
Eve sees g, p, A=8, B=19 – recovering `a` or `b` requires solving
the Discrete Logarithm Problem (hard for large p).

## ECDH (Elliptic Curve Diffie-Hellman)
Same idea but using points on an elliptic curve instead of integers.
Much smaller keys for the same security: 256-bit ECDH ≈ 3072-bit DH.
Used in TLS 1.3, Signal, WireGuard.

## Files to Create
- `dh.h / .c`         – classic DH with 64-bit or big-integer p
- `ecdh_stub.h`       – placeholder for ECDH (complex, but important to name)
- `dh_handshake.h/.c` – integrate DH into the Emes connection setup


========================================
Directory : ./crypto/hashing
File Name : README.md
Full Path : ./crypto/hashing/README.md
----------------------------------------
# crypto/hashing/  –  Cryptographic Hash Functions (TODO)

## What Is a Hash Function?
A function H(m) that:
  1. Accepts input of **any length**
  2. Produces output of **fixed length** (e.g. 256 bits)
  3. Is **one-way** – you cannot reverse it
  4. Is **collision-resistant** – two different inputs should not produce the same output

## What Goes Here

### SHA-256 (Priority)
The workhorse of modern cryptography.
Used in: Bitcoin, TLS, Git, HMAC, JWT, password hashing (with bcrypt/PBKDF2 on top).
Output: 32 bytes (256 bits).

### SHA-1 (Historical / Educational)
Broken for collision resistance (since 2017 – SHAttered attack).
Still appears in legacy systems. Good to implement to understand *why* it broke.

### MD5 (Historical / Educational)
128-bit output. Broken. Fast to implement. Shows the evolution of hash design.

## Hashing in the Context of Emes
Once `authentication/` is implemented, every message sent over the wire
will carry a `HMAC-SHA256(session_key, ciphertext)` tag.
The receiver checks the tag BEFORE decrypting – this is the
**Encrypt-then-MAC** (EtM) construction used in TLS 1.3.

## Files to Create
- `sha256.h / .c`   – SHA-256 from scratch
- `sha1.h / .c`     – SHA-1 (educational)
- `md5.h / .c`      – MD5 (educational, broken – note clearly)
- `hash_utils.h`    – common hex-encoding helpers


========================================
Directory : ./crypto/key_distribution
File Name : README.md
Full Path : ./crypto/key_distribution/README.md
----------------------------------------
# crypto/key_distribution/  –  Key Distribution (TODO)

## The Problem
AES needs BOTH sides to share the same secret key.
But how do you share a secret key over a network that an attacker is watching?
Sending it in plaintext is obviously useless.
This is the **Key Distribution Problem** – one of the oldest in cryptography.

## What Goes Here

### Diffie-Hellman Key Exchange (see also `../diffie_hellman/`)
Alice and Bob agree on a shared secret **without ever sending it**:

```
Public params: prime p, generator g

Alice:  picks private a   →  sends  A = g^a mod p
Bob:    picks private b   →  sends  B = g^b mod p

Shared secret = B^a mod p  (Alice computes)
              = A^b mod p  (Bob computes)
              = g^(ab) mod p   ← same result!
```
An eavesdropper sees A, B, g, p – but computing `a` from `g^a mod p`
is the **Discrete Logarithm Problem** (computationally hard).

### RSA Key Transport
Server generates an RSA key pair, publishes its public key.
Client encrypts the AES session key with the server's public key.
Only the server (holding the private key) can decrypt it.
After that, AES takes over for bulk data.

### X3DH (Extended Triple Diffie-Hellman)
Used in Signal / WhatsApp.  Provides **forward secrecy** – if your
long-term private key is ever stolen, past messages stay safe because
they were encrypted with temporary keys that no longer exist.

### KDC (Key Distribution Center)
Used in Kerberos (Active Directory, enterprise auth).
A trusted third party issues session tickets; no direct key exchange needed.

## Files to Create
- `dh_exchange.h / .c`     – basic Diffie-Hellman
- `rsa_key_transport.h / .c` – RSA-wrapped AES key delivery
- `session_manager.h / .c`   – manages per-connection session keys


========================================
Directory : ./crypto/rsa
File Name : rsa.c
Full Path : ./crypto/rsa/rsa.c
----------------------------------------
/*
 * crypto/rsa/rsa.c  –  RSA implementation (educational, 32-bit modulus)
 *
 * Every mathematical building block is explained in plain language.
 * Follow along from top to bottom to understand the whole algorithm.
 */
#include <stdio.h>
#include <string.h>
#include <time.h>
#include "rsa.h"

/* ================================================================
 *  Linear Congruential Generator (LCG)  –  our pseudo-RNG
 *
 *  We need random numbers to generate primes.  A real system would
 *  use /dev/urandom, but for portability we use a classic LCG.
 *  Formula: state = state × A + C   (Knuth's constants)
 * ================================================================ */
static uint64_t lcg_state;

static void lcg_seed(uint64_t seed) {
    lcg_state = seed ? seed : (uint64_t)time(NULL) ^ 0xDEADBEEFULL;
}

static uint64_t lcg_next(void) {
    lcg_state = lcg_state * 6364136223846793005ULL + 1442695040888963407ULL;
    return lcg_state;
}

/* ================================================================
 *  Modular exponentiation:  base^exp mod m
 *
 *  Naively computing base^exp overflows instantly for large exp.
 *  Solution: "square and multiply" – only keep the remainder at each step.
 *
 *  Example: 3^13 mod 7
 *    13 in binary = 1101
 *    result = 1
 *    bit 3 set: result = (1×3) mod 7 = 3;   base = 3²  mod 7 = 2
 *    bit 2 set: result = (3×2) mod 7 = 6;   base = 2²  mod 7 = 4
 *    bit 1 clear:                            base = 4²  mod 7 = 2
 *    bit 0 set: result = (6×2) mod 7 = 5
 *    Answer: 5  (verify: 3^13 = 1594323 → 1594323 mod 7 = 5 ✓)
 *
 *  We use __uint128_t so (a × b) doesn't overflow for 64-bit operands.
 * ================================================================ */
static uint64_t mod_pow(uint64_t base, uint64_t exp, uint64_t mod) {
    if (mod == 1) return 0;
    uint64_t result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1)
            result = (uint64_t)((__uint128_t)result * base % mod);
        base = (uint64_t)((__uint128_t)base * base % mod);
        exp >>= 1;
    }
    return result;
}

/* ================================================================
 *  Miller-Rabin primality test
 *
 *  "Is n prime?"  Brute-force trial division is too slow for large n.
 *  Miller-Rabin is a probabilistic test: for each witness a, if
 *  n passes all checks it is "probably prime".
 *
 *  With the 12 witnesses below the test is DETERMINISTIC for all
 *  n < 3.3 × 10^24 – more than enough for our 32-bit modulus.
 * ================================================================ */
static int miller_rabin_witness(uint64_t n, uint64_t a) {
    if (n < 2)  return 0;
    if (n == 2) return 1;
    if (n % 2 == 0) return 0;

    /* Write n-1 as 2^r × d */
    uint64_t d = n - 1;
    int r = 0;
    while (d % 2 == 0) { d /= 2; r++; }

    uint64_t x = mod_pow(a % n, d, n);
    if (x == 1 || x == n - 1) return 1;

    for (int i = 0; i < r - 1; i++) {
        x = (uint64_t)((__uint128_t)x * x % n);
        if (x == n - 1) return 1;
    }
    return 0;
}

static int is_prime(uint64_t n) {
    if (n < 2)  return 0;
    if (n == 2 || n == 3 || n == 5 || n == 7) return 1;
    if (n % 2 == 0 || n % 3 == 0 || n % 5 == 0) return 0;

    static const uint64_t W[] = {2,3,5,7,11,13,17,19,23,29,31,37};
    for (int i = 0; i < 12; i++) {
        if (n == W[i]) return 1;
        if (!miller_rabin_witness(n, W[i])) return 0;
    }
    return 1;
}

/* Generate a random prime in [lo, hi) using the LCG */
static uint64_t gen_prime(uint64_t lo, uint64_t hi) {
    uint64_t range = hi - lo;
    for (;;) {
        uint64_t c = lo + (lcg_next() % range);
        if (c % 2 == 0) c++;     /* primes > 2 are odd */
        if (c >= hi) continue;
        if (is_prime(c)) return c;
    }
}

/* ================================================================
 *  Extended Euclidean Algorithm  →  modular inverse
 *
 *  Find x such that:  a × x ≡ 1 (mod m)
 *
 *  How: keep applying the GCD recurrence but track linear combinations.
 *  At the end, old_s × a + old_t × m = gcd(a, m).
 *  If gcd == 1, then old_s is our inverse (mod m).
 *
 *  This is used to find d from e: e × d ≡ 1 (mod φ(n))
 * ================================================================ */
static uint64_t mod_inverse(uint64_t a, uint64_t m) {
    int64_t old_r = (int64_t)a,  r = (int64_t)m;
    int64_t old_s = 1,           s = 0;
    while (r != 0) {
        int64_t q = old_r / r, tmp;
        tmp = r;   r   = old_r - q * r;   old_r = tmp;
        tmp = s;   s   = old_s - q * s;   old_s = tmp;
    }
    if (old_s < 0) old_s += (int64_t)m;
    return (uint64_t)old_s;
}

static uint64_t gcd(uint64_t a, uint64_t b) {
    while (b) { uint64_t t = b; b = a % b; a = t; }
    return a;
}

/* ================================================================
 *  Key Generation
 * ================================================================ */
void rsa_keygen(RSA_PubKey *pub, RSA_PrivKey *priv, uint64_t seed) {
    lcg_seed(seed);

    uint64_t p, q;
    /* 16-bit primes → n fits in 32 bits; each byte (0-255) safely < n */
    do {
        p = gen_prime(32771, 65521);
        q = gen_prime(32771, 65521);
    } while (p == q);

    uint64_t n   = p * q;
    uint64_t phi = (p - 1) * (q - 1);

    /* e = 65537 is the conventional public exponent (prime, fast to compute with) */
    uint64_t e = 65537;
    while (gcd(e, phi) != 1) e += 2;   /* fallback – rare with prime phi factors */

    uint64_t d = mod_inverse(e, phi);

    pub->n  = n;   pub->e  = e;
    priv->n = n;   priv->d = d;
}

/* ================================================================
 *  Encrypt / Decrypt
 * ================================================================ */
uint64_t rsa_encrypt_val(const RSA_PubKey *pub, uint64_t m) {
    return mod_pow(m, pub->e, pub->n);
}

uint64_t rsa_decrypt_val(const RSA_PrivKey *priv, uint64_t c) {
    return mod_pow(c, priv->d, priv->n);
}

void rsa_encrypt_msg(const RSA_PubKey *pub,
                     const uint8_t *in, size_t len,
                     uint64_t *out_enc) {
    for (size_t i = 0; i < len; i++)
        out_enc[i] = rsa_encrypt_val(pub, (uint64_t)in[i]);
}

void rsa_decrypt_msg(const RSA_PrivKey *priv,
                     const uint64_t *in, size_t len,
                     uint8_t *out_dec) {
    for (size_t i = 0; i < len; i++)
        out_dec[i] = (uint8_t)rsa_decrypt_val(priv, in[i]);
    out_dec[len] = '\0';
}

void rsa_print_keys(const RSA_PubKey *pub, const RSA_PrivKey *priv) {
    printf("[RSA] Public  key  →  n=%-12llu  e=%llu\n",
           (unsigned long long)pub->n, (unsigned long long)pub->e);
    printf("[RSA] Private key  →  n=%-12llu  d=%llu\n",
           (unsigned long long)priv->n, (unsigned long long)priv->d);
}


========================================
Directory : ./crypto/rsa
File Name : rsa.h
Full Path : ./crypto/rsa/rsa.h
----------------------------------------
/*
 * crypto/rsa/rsa.h  –  RSA asymmetric encryption (educational)
 *
 * RSA is an ASYMMETRIC cipher: you encrypt with one key and decrypt
 * with a mathematically related but DIFFERENT key.
 *
 * Mental model
 * ────────────
 *   Key generation:
 *     1. Pick two large primes p and q
 *     2. n = p × q                      ← the modulus (public)
 *     3. φ(n) = (p-1)(q-1)              ← Euler's totient
 *     4. Pick e coprime to φ(n)         ← public exponent (usually 65537)
 *     5. d = modular_inverse(e, φ(n))   ← private exponent
 *
 *   Encrypt: c = m^e  mod n             ← anyone can do this (public key)
 *   Decrypt: m = c^d  mod n             ← only key owner can do this
 *
 *   Security: breaking RSA requires factoring n back into p and q.
 *             With large primes (2048+ bits) this is computationally infeasible.
 *
 * NOTE: This implementation uses 16-bit primes → 32-bit modulus.
 *       It is purely educational.  Real RSA uses 2048–4096 bit keys.
 *       Each plaintext byte is encrypted individually so m < n always holds.
 */
#ifndef RSA_H
#define RSA_H

#include <stdint.h>
#include <stddef.h>

typedef struct { uint64_t n; uint64_t e; } RSA_PubKey;
typedef struct { uint64_t n; uint64_t d; } RSA_PrivKey;

/* Generate a key pair.  seed → PRNG (0 = use time-based seed). */
void rsa_keygen(RSA_PubKey *pub, RSA_PrivKey *priv, uint64_t seed);

/* Single-value encrypt / decrypt */
uint64_t rsa_encrypt_val(const RSA_PubKey  *pub,  uint64_t m);
uint64_t rsa_decrypt_val(const RSA_PrivKey *priv, uint64_t c);

/*
 * Message-level helpers: encrypt/decrypt byte arrays.
 * Each byte is mapped to one uint64_t (8 bytes), so ciphertext is 8× larger.
 * out_enc must hold at least (len * sizeof(uint64_t)) bytes.
 * out_dec must hold at least len+1 bytes.
 */
void rsa_encrypt_msg(const RSA_PubKey  *pub,  const uint8_t *in, size_t len, uint64_t *out_enc);
void rsa_decrypt_msg(const RSA_PrivKey *priv, const uint64_t *in, size_t len, uint8_t *out_dec);

void rsa_print_keys(const RSA_PubKey *pub, const RSA_PrivKey *priv);

#endif /* RSA_H */


========================================
Directory : .
File Name : emes.conf
Full Path : ./emes.conf
----------------------------------------
# ============================================================
#  Emes - Encrypted Messaging System  |  Configuration File
#  Loaded at startup by emes_peer BEFORE the interactive
#  console opens.
#
#  Every Emes node is a PEER: it listens on PORT below for
#  inbound connections, and can also "connect <ip> <port>" out
#  to any other peer from its CLI.
# ============================================================

# Transport protocol used by this node.
# Both sides MUST have the same value, or the handshake will
# be rejected.
# Options: TCP | UDP
PROTOCOL=TCP

# Encryption algorithm.
# Options: AES | RSA
CRYPTO=AES

# Port THIS peer listens on for inbound connections.
# Override at the command line for local testing:
#   ./emes_peer 6001
#   ./emes_peer 6002
PORT=6000


========================================
Directory : .
File Name : Makefile
Full Path : ./Makefile
----------------------------------------
# ============================================================
#  Emes Makefile
#  Builds: peer/emes_peer  (one binary - every node is a peer)
#
#  Usage:
#    make                 - build emes_peer
#    make clean           - remove binary
#    make run             - run on the default port from emes.conf
#    make run PORT=6001   - run on a specific port (overrides emes.conf)
#
#  Local (single-machine / WSL2) testing:
#    make
#    cd peer && cp ../emes.conf .
#    ./emes_peer 6001        # terminal 1
#    ./emes_peer 6002        # terminal 2
#    (in terminal 2)  > connect 127.0.0.1 6001
# ============================================================

CC      = gcc
CFLAGS  = -Wall -Wextra -O2 -pthread -std=c11
LDFLAGS = -pthread

SRCS = config/config.c       \
       cons/constraints.c     \
       crypto/aes/aes.c      \
       crypto/rsa/rsa.c      \
       crypto/crypto.c       \
       peer/peer.c

BIN = peer/emes_peer

.PHONY: all clean run

all: $(BIN)
	@echo ""
	@echo "  Built: $(BIN)"
	@echo ""
	@echo "  Run:   cd peer && cp ../emes.conf . && ./emes_peer [port]"
	@echo ""

$(BIN): $(SRCS)
	$(CC) $(CFLAGS) -o $@ $(SRCS) $(LDFLAGS)

clean:
	rm -f $(BIN)

run: $(BIN)
	cd peer && cp -n ../emes.conf . 2>/dev/null; ./emes_peer $(PORT)


========================================
Directory : ./peer
File Name : emes.conf
Full Path : ./peer/emes.conf
----------------------------------------
# ============================================================
#  Emes - Encrypted Messaging System  |  Configuration File
#  Loaded at startup by emes_peer BEFORE the interactive
#  console opens.
#
#  Every Emes node is a PEER: it listens on PORT below for
#  inbound connections, and can also "connect <ip> <port>" out
#  to any other peer from its CLI.
# ============================================================

# Transport protocol used by this node.
# Both sides MUST have the same value, or the handshake will
# be rejected.
# Options: TCP | UDP
PROTOCOL=TCP

# Encryption algorithm.
# Options: AES | RSA
CRYPTO=AES

# Port THIS peer listens on for inbound connections.
# Override at the command line for local testing:
#   ./emes_peer 6001
#   ./emes_peer 6002
PORT=6000


========================================
Directory : ./peer
File Name : emes_peer
Full Path : ./peer/emes_peer
----------------------------------------
,,,

========================================
Directory : ./peer
File Name : peer.c
Full Path : ./peer/peer.c
----------------------------------------
/*
 * peer/peer.c  –  Emes Peer
 *
 * Architecture:
 *   main thread     →  reads emes.conf (+ optional CLI port override),
 *                       inits crypto, binds/listens on our PORT, runs CLI
 *   accept_thread   →  blocks on accept(); for every inbound connection,
 *                       performs the handshake as RESPONDER, then spawns
 *                       a conn_thread
 *   conn_thread(s)  →  one per connection (inbound OR outbound); receives
 *                       & decrypts messages and prints them
 *
 *   All access to the connection table and crypto context is protected
 *   by g_mutex.
 *
 * Peer model:
 *   There is no "client" or "server" anymore.  Every running emes_peer
 *   listens on its own port AND can dial out to any other peer.  Two
 *   peers on the SAME machine (e.g. two WSL2 terminals, both 127.0.0.1)
 *   just need DIFFERENT ports:
 *
 *     # terminal 1
 *     ./emes_peer 6001
 *
 *     # terminal 2
 *     ./emes_peer 6002
 *     > connect 127.0.0.1 6001
 *
 *   con_is_self() only rejects a connect attempt that targets this
 *   peer's OWN <ip>:<port> – same IP with a different port is fine.
 *
 * Wire format:
 *   [ 4-byte network-order length ][ <length> bytes of ciphertext ]
 *
 * Handshake (first exchange after TCP connect, regardless of who
 * dialled whom):
 *   Initiator → Responder : 4-byte protocol magic (EMES_MAGIC_TCP/_UDP)
 *   Responder → Initiator : 1 byte  0x01 (OK) or 0xFF (reject)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <errno.h>
#include <pthread.h>
#include <arpa/inet.h>
#include <sys/socket.h>
#include <netinet/in.h>

#include "../config/config.h"
#include "../cons/constraints.h"
#include "../crypto/crypto.h"
#include "peer.h"

/* ---- Globals (all access via g_mutex) ---- */
static EamesConfig     g_cfg;
static CryptoCtx       g_crypto;
static int             g_listen_fd = -1;
static pthread_mutex_t g_mutex     = PTHREAD_MUTEX_INITIALIZER;

/* ---- Per-connection thread argument ---- */
typedef struct {
    int  fd;
    char ip[INET_ADDRSTRLEN];
    int  port;
} ConnArg;

/* ================================================================
 *  Utility: hex-dump the first <=64 bytes of a buffer.
 *  Lets you SEE the ciphertext flying over the socket.
 * ================================================================ */
static void hexdump(const char *tag, const uint8_t *data, size_t len) {
    printf("[%-12s] ", tag);
    size_t show = len < 64 ? len : 64;
    for (size_t i = 0; i < show; i++) printf("%02x", data[i]);
    if (len > 64) printf("...");
    printf("  (%zu bytes)\n", len);
}

/* ================================================================
 *  Utility: recv exactly 'n' bytes (handles partial reads)
 * ================================================================ */
static int recv_exact(int fd, void *buf, size_t n) {
    size_t got = 0;
    while (got < n) {
        ssize_t r = recv(fd, (char *)buf + got, n - got, 0);
        if (r <= 0) return -1;
        got += (size_t)r;
    }
    return 0;
}

/* ================================================================
 *  Utility: encrypt and send a plaintext string to a specific fd
 * ================================================================ */
static int emes_send(int fd, const char *text) {
    uint8_t cipher[RECV_BUF * 8];
    size_t  clen;

    pthread_mutex_lock(&g_mutex);
    clen = crypto_encrypt(&g_crypto,
                          (const uint8_t *)text, strlen(text),
                          cipher, sizeof(cipher));
    pthread_mutex_unlock(&g_mutex);

    if (clen == 0) { fprintf(stderr, "[peer] Encryption failed\n"); return -1; }

    hexdump("tx-cipher", cipher, clen);

    uint32_t len_net = htonl((uint32_t)clen);
    if (send(fd, &len_net, 4, 0) < 4)              return -1;
    if (send(fd, cipher, clen, 0) < (ssize_t)clen) return -1;
    return 0;
}

/* ================================================================
 *  Connection handler thread
 *  One of these runs for each connection, whether WE dialled out or
 *  the other peer dialled in.
 * ================================================================ */
static void *conn_thread(void *arg) {
    ConnArg *ca  = (ConnArg *)arg;
    int      fd  = ca->fd;
    char     ip[INET_ADDRSTRLEN];
    int      port = ca->port;
    snprintf(ip, sizeof(ip), "%s", ca->ip);
    free(ca);

    uint8_t cipher[RECV_BUF];
    uint8_t plain [RECV_BUF + 1];

    while (1) {
        /* ---- Read 4-byte length header ---- */
        uint32_t len_net = 0;
        if (recv_exact(fd, &len_net, 4) < 0) break;

        uint32_t clen = ntohl(len_net);
        if (clen == 0 || clen > sizeof(cipher)) {
            fprintf(stderr, "[peer] Bad length %u from %s:%d\n", clen, ip, port);
            break;
        }

        /* ---- Read ciphertext ---- */
        if (recv_exact(fd, cipher, clen) < 0) break;

        hexdump("rx-cipher", cipher, clen);

        /* ---- Decrypt ---- */
        pthread_mutex_lock(&g_mutex);
        size_t plen = crypto_decrypt(&g_crypto, cipher, clen, plain, sizeof(plain) - 1);
        pthread_mutex_unlock(&g_mutex);

        plain[plen] = '\0';
        printf("\n[%s:%d] \"%s\"\n> ", ip, port, plain);
        fflush(stdout);
    }

    printf("\n[peer] %s:%d disconnected.\n> ", ip, port);
    fflush(stdout);

    pthread_mutex_lock(&g_mutex);
    con_remove_connection(fd);
    pthread_mutex_unlock(&g_mutex);
    close(fd);
    return NULL;
}

/* ================================================================
 *  Handshake as RESPONDER (someone connected to US)
 *
 *  Reads the peer's protocol magic and replies with ack/reject.
 *  Returns 0 on success, -1 if rejected.
 * ================================================================ */
static int handshake_as_responder(int fd, const char *peer_ip) {
    /* Step 1: connection table capacity */
    pthread_mutex_lock(&g_mutex);
    int full = (con_count_active() >= MAX_CONNECTIONS);
    pthread_mutex_unlock(&g_mutex);
    if (full) {
        printf("[con] REJECTED %s – connection table full.\n", peer_ip);
        uint8_t rej = EMES_ACK_REJECT;
        send(fd, &rej, 1, 0);
        return -1;
    }

    /* Step 2: read peer's protocol magic */
    uint32_t magic = 0;
    if (recv_exact(fd, &magic, 4) < 0) return -1;
    magic = ntohl(magic);

    Protocol peer_proto = (magic == EMES_MAGIC_TCP) ? PROTO_TCP : PROTO_UDP;
    if (!con_protocol_match(peer_proto, g_cfg.protocol)) {
        printf("[con] REJECTED %s – protocol mismatch (peer=%s, us=%s)\n",
               peer_ip,
               protocol_str(peer_proto),
               protocol_str(g_cfg.protocol));
        uint8_t rej = EMES_ACK_REJECT;
        send(fd, &rej, 1, 0);
        return -1;
    }

    /* Step 3: accept */
    uint8_t ack = EMES_ACK_OK;
    send(fd, &ack, 1, 0);
    printf("[con] ACCEPTED %s – protocol %s OK.\n",
           peer_ip, protocol_str(g_cfg.protocol));
    return 0;
}

/* ================================================================
 *  Handshake as INITIATOR (WE connected to someone)
 *
 *  Sends our protocol magic and waits for ack/reject.
 *  Returns 0 on success, -1 if rejected.
 * ================================================================ */
static int handshake_as_initiator(int fd, const char *peer_label) {
    uint32_t magic = htonl(g_cfg.protocol == PROTO_TCP ? EMES_MAGIC_TCP : EMES_MAGIC_UDP);
    if (send(fd, &magic, 4, 0) < 4) return -1;

    uint8_t ack = 0;
    if (recv(fd, &ack, 1, 0) <= 0) return -1;

    if (ack != EMES_ACK_OK) {
        printf("[peer] %s rejected our connection (protocol mismatch or table full).\n",
               peer_label);
        return -1;
    }
    printf("[peer] Handshake with %s OK  (protocol: %s)\n",
           peer_label, protocol_str(g_cfg.protocol));
    return 0;
}

/* ================================================================
 *  Accept loop – runs in a background thread
 *  Handles every INBOUND connection to our listening port.
 * ================================================================ */
static void *accept_thread(void *arg) {
    (void)arg;
    struct sockaddr_in peer;
    socklen_t          plen = sizeof(peer);

    while (1) {
        int cfd = accept(g_listen_fd, (struct sockaddr *)&peer, &plen);
        if (cfd < 0) {
            if (errno == EINVAL || errno == EBADF) break; /* socket closed */
            perror("[peer] accept");
            continue;
        }

        char ip[INET_ADDRSTRLEN];
        inet_ntop(AF_INET, &peer.sin_addr, ip, sizeof(ip));
        int port = ntohs(peer.sin_port);
        printf("\n[peer] Incoming connection from %s:%d\n", ip, port);

        if (handshake_as_responder(cfd, ip) < 0) { close(cfd); printf("> "); fflush(stdout); continue; }

        pthread_mutex_lock(&g_mutex);
        con_add_connection(ip, port, cfd);
        pthread_mutex_unlock(&g_mutex);

        ConnArg *ca = malloc(sizeof(*ca));
        ca->fd   = cfd;
        ca->port = port;
        snprintf(ca->ip, sizeof(ca->ip), "%s", ip);

        pthread_t tid;
        pthread_create(&tid, NULL, conn_thread, ca);
        pthread_detach(tid);

        printf("> ");
        fflush(stdout);
    }
    return NULL;
}

/* ================================================================
 *  CLI: "connect <ip> <port>"  –  open an OUTBOUND connection to
 *  another peer.
 * ================================================================ */
static void do_connect(const char *raw_ip, int port) {
    char ip[INET_ADDRSTRLEN] = {0};
    snprintf(ip, sizeof(ip), "%.*s", INET_ADDRSTRLEN - 1, raw_ip);

    if (port <= 0 || port > 65535) {
        printf("[peer] Invalid port: %d\n", port);
        return;
    }

    /* Refuse to connect to OUR OWN <ip>:<port> */
    if (con_is_self(ip, port, g_cfg.port)) {
        printf("[con] REJECTED – %s:%d is this peer's own listening address.\n", ip, port);
        return;
    }

    printf("[peer] Connecting to %s:%d ...\n", ip, port);

    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) { perror("socket"); return; }

    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET;
    addr.sin_port   = htons((uint16_t)port);
    if (inet_pton(AF_INET, ip, &addr.sin_addr) != 1) {
        fprintf(stderr, "[peer] Invalid IP: %s\n", ip);
        close(fd); return;
    }
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        perror("[peer] connect"); close(fd); return;
    }

    char label[64];
    snprintf(label, sizeof(label), "%s:%d", ip, port);
    if (handshake_as_initiator(fd, label) < 0) { close(fd); return; }

    pthread_mutex_lock(&g_mutex);
    int idx = con_add_connection(ip, port, fd);
    pthread_mutex_unlock(&g_mutex);

    if (idx < 0) { printf("[con] Connection table full\n"); close(fd); return; }

    ConnArg *ca = malloc(sizeof(*ca));
    ca->fd   = fd;
    ca->port = port;
    snprintf(ca->ip, sizeof(ca->ip), "%s", ip);

    pthread_t tid;
    pthread_create(&tid, NULL, conn_thread, ca);
    pthread_detach(tid);

    printf("[peer] Connection to %s established (slot %d).\n", label, idx);
}

/* ================================================================
 *  Interactive CLI
 * ================================================================ */
static void cli_loop(void) {
    printf("\n+----------------------------------------+\n");
    printf("|   Emes Peer  -  Interactive Shell       |\n");
    printf("+----------------------------------------+\n");
    printf("Listening on 0.0.0.0:%d\n\n", g_cfg.port);
    printf("Commands:\n");
    printf("  list                  - show active connections\n");
    printf("  send <id> <text>      - send encrypted message\n");
    printf("  connect <ip> <port>   - connect to another peer\n");
    printf("  keys                  - show crypto keys\n");
    printf("  quit                  - shutdown\n\n> ");
    fflush(stdout);

    char line[512];
    while (fgets(line, sizeof(line), stdin)) {
        line[strcspn(line, "\n")] = '\0';

        if (strcmp(line, "list") == 0) {
            con_list_connections();

        } else if (strncmp(line, "send ", 5) == 0) {
            int  id = -1;
            char msg[480] = {0};
            if (sscanf(line + 5, "%d %479[^\n]", &id, msg) == 2 &&
                id >= 0 && id < MAX_CONNECTIONS && g_connections[id].active) {
                emes_send(g_connections[id].fd, msg);
            } else {
                printf("Usage: send <slot_id> <text>   (use 'list' for slot IDs)\n");
            }

        } else if (strncmp(line, "connect ", 8) == 0) {
            char ip[64] = {0};
            int  port   = 0;
            if (sscanf(line + 8, "%63s %d", ip, &port) == 2) {
                do_connect(ip, port);
            } else {
                printf("Usage: connect <ip> <port>\n");
            }

        } else if (strcmp(line, "keys") == 0) {
            crypto_print_keys(&g_crypto);

        } else if (strcmp(line, "quit") == 0) {
            printf("[peer] Shutting down.\n");
            close(g_listen_fd);
            exit(0);

        } else if (strlen(line) > 0) {
            printf("Unknown command.  Try: list | send <id> <text> | connect <ip> <port> | keys | quit\n");
        }

        printf("> ");
        fflush(stdout);
    }
}

/* ================================================================
 *  main
 * ================================================================ */
int main(int argc, char *argv[]) {
    printf("==============================================\n");
    printf("   Emes  -  Encrypted Messaging  (Peer)      \n");
    printf("==============================================\n\n");

    /* 1. Load configuration */
    config_load(&g_cfg, CONFIG_FILE);

    /* Optional: ./emes_peer <port>  overrides PORT from emes.conf.
     * This is the easiest way to run several peers on one machine. */
    if (argc >= 2) {
        int p = atoi(argv[1]);
        if (p > 0 && p <= 65535) {
            g_cfg.port = p;
        } else {
            fprintf(stderr, "[peer] Ignoring invalid port argument '%s'\n", argv[1]);
        }
    }

    config_print(&g_cfg);
    printf("\n");

    /* 2. Initialise cryptography */
    crypto_init(&g_crypto, g_cfg.crypto, 0);
    printf("\n");

    /* 3. Create, bind, and listen on our PORT */
    g_listen_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (g_listen_fd < 0) { perror("socket"); return 1; }

    int opt = 1;
    setsockopt(g_listen_fd, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

    struct sockaddr_in sa = {0};
    sa.sin_family      = AF_INET;
    sa.sin_addr.s_addr = INADDR_ANY;
    sa.sin_port        = htons((uint16_t)g_cfg.port);

    if (bind(g_listen_fd, (struct sockaddr *)&sa, sizeof(sa)) < 0) {
        perror("bind");
        fprintf(stderr, "[peer] Is port %d already in use? Try: ./emes_peer <other_port>\n", g_cfg.port);
        return 1;
    }
    if (listen(g_listen_fd, MAX_CONNECTIONS) < 0) {
        perror("listen"); return 1;
    }

    printf("[peer] Listening on 0.0.0.0:%d\n", g_cfg.port);

    /* 4. Spawn accept loop in background */
    pthread_t atid;
    pthread_create(&atid, NULL, accept_thread, NULL);
    pthread_detach(atid);

    /* 5. Run interactive CLI on main thread */
    cli_loop();
    return 0;
}


========================================
Directory : ./peer
File Name : peer.h
Full Path : ./peer/peer.h
----------------------------------------
/*
 * peer/peer.h  –  Emes peer public interface
 *
 * Emes is now PEER-TO-PEER.  There is one binary, emes_peer, and every
 * running instance is equal: it LISTENS on its own port for inbound
 * connections AND can CONNECT OUT to any other peer's <ip>:<port> via
 * the interactive CLI.
 *
 * Usage:
 *   ./emes_peer [port]
 *     - if [port] is given, it overrides PORT from emes.conf
 *       for this run only (handy for running several peers on one
 *       machine, e.g. several WSL2 terminals all on 127.0.0.1).
 *
 * CLI commands:
 *   list                  – show all active connections
 *   send <id> <text>      – encrypt and send text over connection #id
 *   connect <ip> <port>   – open an outbound connection to another peer
 *   keys                  – print active crypto keys
 *   quit                  – shut down
 *
 * Wire format (unchanged):
 *   [ 4-byte network-order length ][ <length> bytes of ciphertext ]
 *
 * Handshake (first exchange after TCP connect, regardless of who
 * dialled whom):
 *   Initiator → Responder : 4-byte protocol magic (EMES_MAGIC_TCP / _UDP)
 *   Responder → Initiator : 1 byte  0x01 (OK) or 0xFF (reject)
 */
#ifndef PEER_H
#define PEER_H

/* Protocol handshake magic values exchanged at connection setup. */
#define EMES_MAGIC_TCP  0x54435000u   /* "TCP\0" in ASCII */
#define EMES_MAGIC_UDP  0x55445000u   /* "UDP\0" in ASCII */

#define EMES_ACK_OK     0x01u
#define EMES_ACK_REJECT 0xFFu

#define RECV_BUF 8192

#endif /* PEER_H */


========================================
Directory : .
File Name : README.md
Full Path : ./README.md
----------------------------------------
# Emes – Encrypted Messaging System

A C project that simulates how messages are encrypted before travelling
across a network.  Built for the Security and Cryptosystems course at FET UB.

```
Emes/
├── emes.conf              ← edit this BEFORE running anything
├── Makefile
├── config/                ← reads emes.conf; consulted by every other module
│   ├── config.h
│   └── config.c
├── con/                   ← connection constraints (self-connect, protocol, capacity)
│   ├── constraints.h
│   └── constraints.c
├── crypto/                ← THE CORE
│   ├── crypto.h / .c      ← unified AES/RSA dispatch
│   ├── aes/               ← AES-128-CBC  (fully implemented)
│   ├── rsa/               ← RSA           (fully implemented, educational key size)
│   ├── key_distribution/  ← TODO: DH, X3DH, KDC
│   ├── authentication/    ← TODO: HMAC, digital signatures
│   ├── hashing/           ← TODO: SHA-256, SHA-1, MD5
│   └── diffie_hellman/    ← TODO: DH key exchange
└── peer/
    ├── peer.h
    └── peer.c             ← the ONE binary - every node is a peer
```

---

## The peer model

There is no more "server" and "client" – Emes is now **peer-to-peer**.
Every running `emes_peer`:

- **listens** on its own port for inbound connections, and
- can **dial out** to any other peer's `<ip>:<port>` from its CLI.

Both directions use the exact same handshake, the same encrypted
length-prefixed wire format, and the same connection table. Whoever
dials first is the "initiator" of the handshake; the other side is the
"responder" – that's the only asymmetry, and it's per-connection, not
per-node.

---

## Quick Start – two machines on a LAN

### 1. Configure
Edit `emes.conf` on both machines. `PROTOCOL=` and `CRYPTO=` must match
on both sides. `PORT=` is the port that machine listens on.

### 2. Build
```bash
cd Emes
make
```
Requires: `gcc`, `make`, `pthreads` (standard on Linux/macOS/WSL2).

### 3. Run on Machine A (e.g. 192.168.1.10, PORT=6000)
```bash
cd peer
cp ../emes.conf .
./emes_peer
```

### 4. Run on Machine B (e.g. 192.168.1.20, PORT=6000)
```bash
cd peer
cp ../emes.conf .
./emes_peer
```

### 5. Connect them
On Machine B's CLI:
```
> connect 192.168.1.10 6000
```
You'll see the handshake succeed, hex ciphertext fly across the socket,
and decrypted plaintext printed on both ends. Either side can `send` at
any time once connected.

---

## Quick Start – single machine / WSL2 (two peers, one IP)

This is the easiest way to test everything without a second machine.
Open two terminals (e.g. two WSL2 shells):

```bash
# Build once
cd Emes && make
cd peer && cp ../emes.conf .
```

**Terminal 1** (peer A, listens on 6001):
```bash
./emes_peer 6001
```

**Terminal 2** (peer B, listens on 6002):
```bash
./emes_peer 6002
> connect 127.0.0.1 6001
```

Now both terminals show `[con] ACCEPTED` / `Handshake ... OK`. From
either prompt:
```
> list
> send 0 Hello from B!
```

The trailing number on `./emes_peer <port>` overrides `PORT=` from
`emes.conf` for that run only — no need to maintain separate config
files per terminal.

---

## CLI commands

| Command | Effect |
|---------|--------|
| `list` | Show all active connections with slot IDs |
| `send <id> <text>` | Encrypt and send text over connection `<id>` |
| `connect <ip> <port>` | Open an outbound connection to another peer |
| `keys` | Print the active encryption key(s) |
| `quit` | Shut down gracefully |

---

## What con/ enforces

| Rule | Where |
|------|-------|
| Self-connection rejection | `con_is_self(ip, port, own_port)` – blocks `connect <self_ip> <own_port>` only. Same IP + a *different* port (the WSL2 case above) is allowed. |
| Protocol mismatch | `con_protocol_match()` compares the connecting peer's handshake magic against our config |
| Max 32 connections | `con_add_connection()` returns -1 when the table is full |

`con_is_local_ip()` (used internally by `con_is_self`) still walks every
network interface via `getifaddrs()` plus loopback/`127.0.0.1`/`::1`, so
self-detection works correctly whether you're on a LAN or `localhost`.

---

## Wire Format

Every message on the socket uses a simple length-prefixed framing:

```
┌────────────────┬─────────────────────────────────┐
│  4 bytes       │  N bytes                        │
│  msg length    │  ciphertext                     │
│  (network BE)  │  (AES-CBC or RSA-per-byte)       │
└────────────────┴─────────────────────────────────┘
```

Followed by a protocol handshake at connection time (the side that
called `connect` is the initiator, regardless of which peer it is):

```
Initiator → Responder :  4-byte magic  (0x54435000="TCP" or 0x55445000="UDP")
Responder → Initiator :  1-byte ack    (0x01=OK, 0xFF=reject)
```

---

## Crypto Summary

### AES-128-CBC  (`CRYPTO=AES`)
- **Symmetric** – same 16-byte key encrypts and decrypts.
- **CBC mode** – each block XORed with previous ciphertext to prevent pattern leakage.
- **PKCS#7 padding** – pads to 16-byte boundary.
- Key is currently hard-coded (the FIPS-197 test vector).
  When `crypto/key_distribution/` is implemented, it will be negotiated via DH.

### RSA  (`CRYPTO=RSA`)
- **Asymmetric** – encrypted with public key, decrypted with private key.
- Key pair generated at startup using Miller-Rabin primality testing.
- Each byte is encrypted as a separate 64-bit value (demo scale only).
- Real RSA would use OAEP padding and 2048-bit keys.

---

## Next Steps (open folders)

1. **`crypto/diffie_hellman/`** – implement DH so the AES key is negotiated,
   not hard-coded.
2. **`crypto/hashing/`** – implement SHA-256 for integrity checking.
3. **`crypto/authentication/`** – attach an HMAC tag to every message.
4. **`crypto/key_distribution/`** – combine DH + auth into a full handshake
   that replaces the current trivial 4-byte protocol magic.

Each folder has a `README.md` explaining the concept and what to build.

Based on the contract-first and Clean Architecture principles from your Tokos blueprint, here is a folder structure tailored specifically for Hemes (Node.js + PostgreSQL + React).
Because Hemes stores users and credentials on the server (PostgreSQL) for LAN friend discovery while persisting chat history client-side, the backend acts as an Authentication & Presence/Relay Server, and the React frontend manages a Local Chat Vault (using IndexedDB or LocalStorage).

The hemes/ Repository Structure

Hide Code
Download diagram SVG
ASCII
hemes/
├── Makefile                        # Starts DB (5432) -> Backend (8000) -> Frontend (3000) in order
├── README.md                       # Project overview, LAN setup, and quick start
├── CONTRIBUTOR_GUIDE.md            # Contract-first & Clean Architecture rules
├── .gitignore                      # Ignores node_modules/, dist/, build/, .env, local DB data
│
├── docs/                           # Engineering & Security Knowledge Base
│   ├── architecture/
│   │   ├── system-overview.md      # Server-directory vs. client-persisted chat design
│   │   └── osi-data-flow.md        # End-to-end packet & port flow (for club demos)
│   ├── interfaces/
│   │   ├── api-contracts.md        # REST endpoints (register, login, friend search)
│   │   └── ws-protocol.md          # Real-time LAN message relay & framing rules
│   └── decisions/
│       └── decision-register.md    # ADRs (e.g., why chats live client-side instead of Postgres)
│
├── contracts/                      # Single Source of Truth (Define shapes before coding)
│   ├── api/
│   │   └── openapi.yaml            # REST spec for /auth and /users/search
│   ├── schemas/
│   │   ├── user.schema.json        # Unique username, display status, LAN IP/socket metadata
│   │   ├── auth.schema.json        # Registration & login request/response shapes
│   │   └── message.schema.json     # Wire envelope (sender, recipient, ciphertext/payload, timestamp)
│   ├── enums/
│   │   ├── user-status.json        # ONLINE, OFFLINE, AWAY
│   │   └── crypto-mode.json        # NONE, AES_CBC, RSA (honoring original Emes modes)
│   └── protocols/
│       └── ws-events.json          # Real-time event names (MSG_SEND, MSG_DELIVER, TYPING, PRESENCE)
│
├── database/                       # PostgreSQL (Port 5432) — Users & Auth Only
│   ├── migrations/
│   │   └── 001_create_users.sql    # Table: id, username (UNIQUE), password_hash, created_at
│   ├── seeds/
│   │   └── dev_users.sql           # Sample LAN accounts for testing
│   └── scripts/
│       └── init_db.sh              # Initializes schema before backend boots
│
├── apps/
│   ├── backend/                    # Node.js Server (Port 8000) — Clean Architecture
│   │   ├── package.json
│   │   ├── .env.example
│   │   ├── src/
│   │   │   ├── domain/             # Pure business entities & rules (zero framework imports)
│   │   │   │   ├── user/           # User entity, username validation rules
│   │   │   │   ├── auth/           # Credential & session token domain models
│   │   │   │   └── relay/          # Transient message routing rules (no DB persistence)
│   │   │   ├── application/        # Use cases & orchestration
│   │   │   │   ├── register-user.js
│   │   │   │   ├── login-user.js
│   │   │   │   ├── search-friends.js   # Queries Postgres for matching usernames on LAN
│   │   │   │   └── route-message.js    # Forwards live messages between connected LAN sockets
│   │   │   ├── infrastructure/     # Concrete adapters & drivers
│   │   │   │   ├── persistence/    # PostgreSQL pool & user repository (SQL queries live here)
│   │   │   │   ├── security/       # Password hashing (bcrypt/argon2) & JWT/session signing
│   │   │   │   ├── messaging/      # WebSocket connection registry (maps username -> active socket)
│   │   │   │   └── crypto/         # Optional AES/RSA helpers ported from C Emes
│   │   │   ├── interfaces/         # Inbound entry points
│   │   │   │   ├── http/           # Express/Fastify routes & controllers (/auth, /users)
│   │   │   │   └── streams/        # WebSocket gateway for real-time LAN chat delivery
│   │   │   └── server.js           # App entry point (binds Port 8000)
│   │   └── tests/                  # Unit & API integration tests
│   │
│   └── web-client/                 # React Frontend (Port 3000) — Feature Slices
│       ├── package.json
│       ├── src/
│       │   ├── app/                # Root router, auth guard, global layout
│       │   ├── features/           # Vertical feature slices
│       │   │   ├── auth/           # Login & Register forms (username + password)
│       │   │   ├── friend-search/  # Live LAN user search bar & friend list
│       │   │   └── chat/           # Active conversation window, message composer, hex/crypto inspector
│       │   ├── storage/            # Client-Side Chat Persistence (Browser Vault)
│       │   │   ├── chat-db.js      # IndexedDB / LocalStorage wrapper storing conversations locally
│       │   │   └── vault-export.js # Export/clear local chat history per username
│       │   ├── services/           # Typed HTTP clients generated/built from contracts/api/
│       │   │   ├── auth-api.js
│       │   │   └── users-api.js
│       │   ├── streams/            # WebSocket client listening for incoming relayed messages
│       │   │   └── chat-socket.js  # Receives live packets and writes them straight to storage/
│       │   └── components/         # Reusable UI primitives (modals, badges, inputs)
│       └── tests/                  # Component & storage persistence tests
│
├── infra/                          # Deployment & Local Network Orchestration
│   ├── docker/
│   │   └── docker-compose.yml      # Spins up Postgres + Backend + Frontend bound to LAN IP (0.0.0.0)
│   └── ci/
│       └── test-pipeline.yml       # Runs contract validation and tests
│
└── tools/                          # Developer & Club Utilities
    ├── code-generation/
    │   └── sync-contracts.js       # Validates backend & frontend payloads against contracts/
    └── development/
        └── check-lan.sh            # Prints local LAN IP (e.g., 192.168.x.x) so friends can connect
Use code with caution.

How This Architecture Enforces Your Rules

• Strict Startup Order (Makefile): Running make dev starts PostgreSQL (5432) first, waits for readiness, boots Node.js (8000), and finally launches React (3000) bound to 0.0.0.0 so anyone on the same Wi-Fi/LAN can reach your host IP.
• Server vs. Client Responsibility Split:
	• database/ & apps/backend/ only store users (username as unique identifier + password hash) and maintain an in-memory map of which username is currently connected over WebSockets.
	• apps/web-client/src/storage/ handles all chat persistence locally in the browser. When a friend sends a message, Node.js relays the packet over WebSockets and forgets it—the receiving React client saves it straight into its local chat-db.js.
• Built-In Cybersecurity Teaching Seams:
	• infrastructure/persistence/ isolates raw SQL queries (ideal for demonstrating parameterized queries vs. SQL injection).
	• interfaces/streams/ and contracts/protocols/ mirror the wire-framing and encryption concepts from your original C Emes peer.
	• web-client/src/storage/ shows students the trade-offs of client-side storage (privacy from the server vs. XSS/local browser inspection risks).
If you'd like, I can:
• Generate the starter Makefile, database/migrations/001_create_users.sql, and contracts/api/openapi.yaml files
• Scaffold the Node.js infrastructure/messaging/ WebSocket relay and React storage/chat-db.js client persistence code
• Create a tailored CONTRIBUTOR_GUIDE.md specifically for Hemes following your Tokos template

