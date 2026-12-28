import os
import signal
from pathlib import Path

def child():
    def stop(*_):
        Path("flush").write_text(f"{os.getpid()} {os.nice(0)} TERM")
        os._exit(0)
    signal.signal(signal.SIGTERM, stop)
    while True:
        signal.pause()

worker = os.fork()
if not worker:
    child()
zombie = os.fork()
if not zombie:
    os._exit(0)

def reap(*_):
    os.waitpid(zombie, 0)
    if not os.fork():
        if not os.fork():
            import time
            time.sleep(.2)
            Path("orphan").write_text(str(os.getppid()))
        os._exit(0)
    os.wait()
signal.signal(signal.SIGUSR1, reap)
Path("tree").write_text(f"{os.getpid()} {worker} {zombie}\n")
while True:
    signal.pause()
