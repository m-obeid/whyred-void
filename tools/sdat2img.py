#!/usr/bin/env python3
# Rebuild a raw ext4 image from an Android block-based OTA (transfer.list + new.dat)
import sys

BLOCK = 4096


def ranges(spec):
    nums = [int(x) for x in spec.split(",")]
    assert nums[0] == len(nums) - 1
    return [(nums[i], nums[i + 1]) for i in range(1, len(nums), 2)]


def main(transfer_list, new_dat, out_img):
    with open(transfer_list) as f:
        lines = f.read().splitlines()
    version = int(lines[0])
    cmds = lines[4:] if version >= 2 else lines[2:]
    max_block = 0
    with open(new_dat, "rb") as src, open(out_img, "wb") as dst:
        for line in cmds:
            op, _, arg = line.partition(" ")
            if op == "new":
                for start, end in ranges(arg):
                    dst.seek(start * BLOCK)
                    dst.write(src.read((end - start) * BLOCK))
                    max_block = max(max_block, end)
            elif op in ("erase", "zero"):
                for _, end in ranges(arg):
                    max_block = max(max_block, end)
            else:
                sys.exit(f"unsupported op: {op}")
        dst.truncate(max_block * BLOCK)


if __name__ == "__main__":
    main(*sys.argv[1:4])
