"""Read this kernel's BTF, using only named TCP accounting fields."""
from pathlib import Path
from struct import unpack_from


class Types:
    def __init__(self):
        data = Path('/sys/kernel/btf/vmlinux').read_bytes()
        magic, version, _, hdr, off, length, strings, _ = unpack_from('<HBB5I', data)
        assert magic == 0xeb9f and version == 1

        def name(i):
            pos = hdr + strings + i
            return data[pos:data.index(b'\0', pos)].decode()

        self.names = {}
        self.types = [None]
        pos = hdr + off
        while pos < hdr + off + length:
            key, info, size = unpack_from('<III', data, pos)
            pos += 12
            kind, count = (info >> 24) & 31, info & 65535
            fields = []
            if kind in (4, 5):
                self.names[name(key)] = len(self.types)
                for _ in range(count):
                    field, typ, bits = unpack_from('<III', data, pos)
                    fields.append((name(field), typ, bits & 0xffffff))
                    pos += 12
            else:
                pos += {1: 4, 3: 12, 6: 8*count, 13: 8*count, 14: 4,
                        15: 12*count, 17: 4, 19: 12*count}.get(kind, 0)
            self.types.append((kind, size, fields))
        assert pos == hdr + off + length

    def size(self, struct):
        return self.types[self.names[struct]][1]

    def field(self, typ, wanted):
        kind, size, fields = self.types[typ]
        if kind in (8, 9, 10, 11, 18):
            return self.field(size, wanted)
        for key, target, bits in fields:
            if key == wanted:
                return target, bits
            if not key:
                try:
                    member, sub = self.field(target, wanted)
                    return member, bits + sub
                except KeyError:
                    pass
        raise KeyError(wanted)

    def offset(self, path):
        struct, *fields = path.split('.')
        typ, bits = self.names[struct], 0
        for key in fields:
            typ, delta = self.field(typ, key)
            bits += delta
        if bits % 8:
            raise ValueError(path)
        return bits // 8
