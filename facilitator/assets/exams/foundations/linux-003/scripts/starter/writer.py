import os
from pathlib import Path
import signal

log = open("disk/checkout.log","wb")
log.write(b"x" * 8388608)
log.flush()
os.unlink(log.name)
Path("old").write_text(f"{log.fileno()} {os.fstat(log.fileno()).st_ino}\n")
def reopen(*_):
    global log
    log.close()
    log = open("disk/checkout.log","ab")
    log.write(b"reopened\n")
    log.flush()
signal.signal(signal.SIGHUP, reopen)
Path("writer.pid").write_text(str(os.getpid()))
while True:
    signal.pause()
