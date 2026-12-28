import os
import resource
leaked = []

def read_one(path):
    f = open(path)
    leaked.append(f)
    return f.read().strip()

if __name__ == "__main__":
    resource.setrlimit(resource.RLIMIT_NOFILE, (32, 32))
    for n in range(100):
        if n in (0, 12, 99):
            print(n, "FD", len(os.listdir("/proc/self/fd")), flush=True)
        assert read_one("data") == "checkout"
