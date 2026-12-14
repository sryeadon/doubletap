import os
import sys
import tty
import termios

fd = sys.stdin.fileno()
original = termios.tcgetattr(fd)

try:
    tty.setraw(fd)

    # Enable keyboard protocol flags:
    #  1 - Disambiguate escape codes
    #  2 - Report event types
    # 32 - DoubleTap extension
    os.write(1, b"\x1b[>35u")

    os.write(
        1,
        b"DoubleTap protocol monitor\r\n"
        b"Press Escape to exit.\r\n\r\n"
    )

    while True:
        data = os.read(fd, 4096)

        if data in (b"\x1b", b"\x1b[27u"):
            break

        output = (
            f"RAW: {data!r}\r\n"
            f"HEX: {data.hex(' ')}\r\n\r\n"
        )

        os.write(1, output.encode())

finally:
    os.write(1, b"\x1b[<u")
    termios.tcsetattr(fd, termios.TCSADRAIN, original)
