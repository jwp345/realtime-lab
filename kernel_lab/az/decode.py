"""Decode the final record0 main code in each HotSpot dump using LLVM 18."""
import ctypes as c
import pathlib
import re
import sys

lib = c.CDLL("libLLVM-18.so")
for arch in ("X86", "AArch64"):
    for component in ("TargetInfo", "TargetMC", "Disassembler"):
        getattr(lib, "LLVMInitialize" + arch + component)()
lib.LLVMCreateDisasmCPUFeatures.restype = c.c_void_p
lib.LLVMDisasmInstruction.restype = c.c_size_t
for path in pathlib.Path(sys.argv[1]).glob("*asm/*-c?.txt"):
    arm = "ARM64" in str(path)
    dc = c.c_void_p(lib.LLVMCreateDisasmCPUFeatures(
        b"aarch64-linux" if arm else b"x86_64-linux", b"generic",
        b"+lse" if arm else b"", None, 0, None, None))
    assert dc.value
    dump = path.read_text().split("Compiled method (")[-1]
    start, end = [int(x, 16) for x in re.search(
        r"main code\s+\[(0x\w+),(0x\w+)\]", dump).groups()]
    code = b""
    for addr, data in re.findall(r"^  (0x\w+): ([0-9a-f |]+)", dump, re.M):
        if int(addr, 16) >= end:
            break
        assert int(addr, 16) == start + len(code), (path, addr, len(code))
        code += bytes.fromhex(data.replace("|", ""))
    assert len(code) == end-start, (path, len(code), end-start)
    buf = c.create_string_buffer(512)
    i = 0
    with path.with_suffix(".s").open("w") as out:
        while i < len(code):
            size = lib.LLVMDisasmInstruction(dc, code[i:], c.c_uint64(len(code)-i),
                                             c.c_uint64(i), buf, c.c_size_t(len(buf)))
            if size:
                ins = buf.value.decode().strip()
            else:
                size = 4 if arm else 1
                ins = ".data"
            print(f"{i:04x} {code[i:i+size].hex():24} {ins}", file=out)
            i += size
    lib.LLVMDisasmDispose(dc)
    print(path, len(code))
