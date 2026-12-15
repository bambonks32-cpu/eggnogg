import re, struct, sys, subprocess
EXE = "/home/user/eggnogg/.game/yule/eggnoggplus.exe"
data = open(EXE, "rb").read()
# parse sections
pe = struct.unpack_from("<I", data, 0x3c)[0]
nsec = struct.unpack_from("<H", data, pe + 6)[0]
opt = struct.unpack_from("<H", data, pe + 20)[0]
base = struct.unpack_from("<I", data, pe + 24 + 28)[0]
secs = []
off = pe + 24 + opt
for i in range(nsec):
    name = data[off:off+8].rstrip(b"\0")
    vsz, va, rsz, rptr = struct.unpack_from("<IIII", data, off + 8)
    secs.append((base + va, vsz, rsz, rptr, name))
    off += 40
def rd(addr, n):
    for va, vsz, rsz, rptr, name in secs:
        if va <= addr < va + max(vsz, rsz):
            o = addr - va
            if o + n <= rsz:
                return data[rptr+o:rptr+o+n], name
            return None, name
    return None, None
# symbols
syms = {}
out = subprocess.run(["objdump", "-t", EXE], capture_output=True, text=True).stdout
for line in out.splitlines():
    m = re.match(r"\[.*\]\(sec\s+(-?\d+)\).*0x([0-9a-f]+)\s+(\S+)$", line)
    if m:
        pass
for line in out.splitlines():
    m = re.search(r"0x([0-9a-f]{8})\s+(\S+)$", line)
    if m and "(sec" in line:
        syms.setdefault(m.group(1), m.group(2))
start, stop = int(sys.argv[1], 16), int(sys.argv[2], 16)
lines = open(sys.argv[3]).read().splitlines()
for l in lines:
    m = re.match(r"\s*([0-9a-f]+):", l)
    if not m:
        if l.strip().endswith(">:"):
            a = int(l.split()[0], 16)
            if start <= a < stop: print(l)
        continue
    a = int(m.group(1), 16)
    if not (start <= a < stop):
        continue
    ann = []
    for mm in re.finditer(r"(DWORD|QWORD|TBYTE|BYTE|WORD) PTR (?:ds:)?\[?0x([0-9a-f]+)\]?", l):
        kind, addr = mm.group(1), int(mm.group(2), 16)
        b, sec = rd(addr, 8)
        s = syms.get("%08x" % addr, "")
        if b is not None and sec in (b".rdata", b".data", b".text"):
            if kind == "QWORD":
                ann.append("%s=%r" % (s or hex(addr), struct.unpack("<d", b)[0]))
            elif kind == "DWORD":
                f = struct.unpack("<f", b[:4])[0]; i = struct.unpack("<i", b[:4])[0]
                ann.append("%s=f%r/i%d" % (s or hex(addr), f, i))
            else:
                ann.append(s or hex(addr))
        else:
            ann.append("%s(bss)" % (s or hex(addr)))
    for mm in re.finditer(r",0x([0-9a-f]{8})\b", l):
        v = int(mm.group(1), 16)
        if 0x30000000 < v < 0xd0000000:
            ann.append("imm f%r" % struct.unpack("<f", struct.pack("<I", v))[0])
    print(l + ("    ; " + " ".join(ann) if ann else ""))
