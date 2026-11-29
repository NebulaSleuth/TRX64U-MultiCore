#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""C64-vicx (T263 D1, section 4): TRX64-Ultimate's menu.toml and operation list without the ring (Timewarp), the monitor and the online search.

    python3 cut_menu.py desc  <trx64u menu.toml> desc.core.toml > desc.toml     the cut menu, then the core's own tables (one record 6)
    python3 cut_menu.py menu  <trx64u menu.toml>                > the cut menu alone (lib/setlists.py reads it)
    python3 cut_menu.py ops   <trx64u ops_trx64u.txt>           > ops.txt

    --variant wifi [--name "C64 with VIC-X (WiFi)"] before the command: the description of the bundle whose bitstream has the WiFi module and no
    Ethernet MAC (../mono/variant.sh; regen.sh makes every file). Default eth: the Ethernet port and no WiFi.

A top-level table (with the comment lines directly above it) goes when one of its value lines names what is cut; the pages "timewarp" and
"monitor" go out of the Home area, the group "Recording" out of the TRX tab, and the rows of the blocks the bitstream leaves out (UDP streams,
sampler, and WiFi or Ethernet as the variant has it) out of their tabs. Everything else is kept byte for byte, so a renewal from a later
TRX64-Ultimate commit is this script again and a compare.

The wifi variant keeps the three Wi-Fi rows (state, network, address) and takes out the Ethernet rows and the group "Ethernet" (DHCP and the static
address of the wired interface: the WiFi's address settings are the host's, the base reads them at its start). The operation list is the same for
both: net.* and wifi.* are the base's. With --name the [core] name of desc.core.toml is that text: the application starts the
machine only when the bundle's manifest name is the description's name."""
import re
import sys

CUT_COMMON = (r'"@?(tw|ring|monitor|mon|online)\.|F1/(timewarp|monitor)|machine\.save_c64re|machine\.suggest\.(tw|ring|c64re)|'
              r'^ext = "\.(c64re|c64rering|trxring)"|layout = "(terminal|timeline)"|^group = "Recording"|')
# the blocks the bitstream leaves out (mono/core.toml, mono/variant.sh): the UDP streams, the sampler, and the WiFi module's UART (eth) or the
# Ethernet MAC (wifi)
CUTS = {"eth": re.compile(CUT_COMMON + r'^anchor = "F8/expert/(Streams|WiFi)"|^group = "Streams"|^key = "(Vol|Pan) Sampler [LR]"'),
        "wifi": re.compile(CUT_COMMON + r'^anchor = "F8/expert/(Streams|Ethernet)"|^group = "(Streams|Ethernet)"|^key = "(Vol|Pan) Sampler [LR]"')}
# the lists that name a cut group or page
GROUPS = ('groups = ["TRX64", "Recording"]', 'groups = ["TRX64"]')
# base 4.1 (SDK 0.6.1, T273 D4): the task of menu.pad_map_port has one name on every core's Input tab
PADMAP = ('label = "Map USB controller buttons"', 'label = "Map buttons, port 2"')
EDITS = {"eth": (GROUPS, PADMAP,
         ('groups = ["Ethernet", "WiFi", "Services", "Time_synchronization", "Streams", "FTP_hosts"]',
          'groups = ["Ethernet", "Services", "Time_synchronization", "FTP_hosts"]'),
         ('pages = "Network_settings=Ethernet+WiFi+Services+Time_synchronization,Streams,FTP_hosts"',
          'pages = "Network_settings=Ethernet+Services+Time_synchronization,FTP_hosts"'),
         # the vendor's defaults of the static address and gateway are private addresses, which tools/check_public_tree.py lets through only in
         # the files of its list; this file is not in it, so the two defaults are empty here (they count only once DHCP is turned off)
         ('default = "192.168.' + '2.64"', 'default = "0.0.0.0"'), ('default = "192.168.' + '2.1"', 'default = "0.0.0.0"')),
         # wifi: the group "Ethernet" is out, and the static address's defaults with it
         "wifi": (GROUPS, PADMAP,
         ('groups = ["Ethernet", "WiFi", "Services", "Time_synchronization", "Streams", "FTP_hosts"]',
          'groups = ["WiFi", "Services", "Time_synchronization", "FTP_hosts"]'),
         ('pages = "Network_settings=Ethernet+WiFi+Services+Time_synchronization,Streams,FTP_hosts"',
          'pages = "Network_settings=WiFi+Services+Time_synchronization,FTP_hosts"'))}
OPS_CUT = re.compile(r"^(op|state)\t(tw|ring|monitor|mon|online)\.|^(op|state)\tmachine\.(save_c64re|suggest\.(tw|ring|c64re))\b")
HEAD = re.compile(r"^\[")


def blocks(lines):
    """top-level tables: each starts at a line with '[' in column 0; comment and blank lines above it belong to it"""
    out, cur = [], []
    for ln in lines:
        if HEAD.match(ln):
            lead = []
            while cur and (cur[-1].startswith("#") or not cur[-1].strip()):
                lead.insert(0, cur.pop())
            # blank lines stay with the block before; the comment paragraph directly above goes with this one
            while lead and not lead[0].strip():
                cur.append(lead.pop(0))
            if "" in [x.strip() for x in lead]:
                i = max(k for k, x in enumerate(lead) if not x.strip())
                cur.extend(lead[:i + 1])
                lead = lead[i + 1:]
            out.append(cur)
            cur = lead + [ln]
        else:
            cur.append(ln)
    out.append(cur)
    return out


def subcut(block):
    """the Home area: its pages timewarp and monitor (an indented [[area.tab]] up to the next one), with the comment above them"""
    out, i = [], 0
    while i < len(block):
        if block[i].strip() == "[[area.tab]]":
            j = i + 1
            while j < len(block) and block[j].strip() != "[[area.tab]]":
                j += 1
            sub = block[i:j]
            while j == len(block) and sub and not sub[-1].strip():
                sub.pop()
            if any(re.match(r'\s*id = "(timewarp|monitor)"', x) for x in sub):
                while out and out[-1].lstrip().startswith("#"):
                    out.pop()
                i += len(sub)
                continue
        out.append(block[i])
        i += 1
    return out


def core_tables(path, name):
    """desc.core.toml; with a name, the [core] name is that text (the manifest name of the variant's bundle, ../mono/variant.sh)"""
    text = open(path, encoding="utf-8", newline="").read()
    if name:
        text, n = re.subn(r'(?m)^name = "[^"\n]*"', lambda m: 'name = "%s"' % name, text, count=1)
        if n != 1:
            sys.exit("cut_menu.py: desc.core.toml has no [core] name")
    return text


def main(argv):
    variant, name = "eth", ""
    while len(argv) > 1 and argv[0] in ("--variant", "--name"):
        if argv[0] == "--variant":
            variant = argv[1]
        else:
            name = argv[1]
        argv = argv[2:]
    if variant not in CUTS:
        sys.exit("cut_menu.py: --variant eth or wifi")
    CUT, edits = CUTS[variant], EDITS[variant]
    if not argv or argv[0] not in ("menu", "ops", "desc") or len(argv) != (3 if argv[0] == "desc" else 2):
        sys.exit(__doc__)
    lines = open(argv[1], encoding="utf-8", newline="").read().split("\n")
    if argv[0] == "ops":
        sys.stdout.buffer.write("\n".join(x for x in lines if not OPS_CUT.search(x)).encode())
        return
    out = []
    for b in blocks(lines):
        body = [x for x in b if not x.lstrip().startswith("#")]
        if body and HEAD.match(body[0]) and any(CUT.search(x.strip()) for x in body) and not body[0].startswith("[[area]]"):
            continue
        if body and body[0].startswith("[[area]]"):
            b = subcut(b)
        out.extend(b)
    text = "\n".join(out)
    for old, new in edits:
        if old not in text:
            sys.exit("cut_menu.py: the menu no longer has the line %s: read the new menu and change EDITS" % old)
        text = text.replace(old, new)
    if argv[0] == "desc":
        made = "# MADE by cut_menu.py desc" if variant == "eth" else "# MADE by cut_menu.py --variant %s desc" % variant
        text = (made + ": TRX64-Ultimate's software/trx64u/base/menu.toml (the commit of ../mono/FROM) without ring, monitor and online\n"
                "# search, then desc.core.toml. Do not edit: change desc.core.toml or cut_menu.py and make it again.\n" + text.rstrip("\n") + "\n\n"
                + core_tables(argv[2], name))
    sys.stdout.buffer.write(text.encode())


if __name__ == "__main__":
    main(sys.argv[1:])
