import socket,os
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
s.settimeout(1)
payload=os.urandom(12)
s.sendto(payload,("192.168.1.20",8080))
assert s.recvfrom(512)==(payload,("192.168.1.20",8080))
print("echo-ok")
