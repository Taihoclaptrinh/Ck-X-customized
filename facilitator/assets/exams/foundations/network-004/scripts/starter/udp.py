import socket
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
s.bind(("192.168.1.20",8080))
while True:
    data,addr=s.recvfrom(512)
    s.sendto(data,addr)
