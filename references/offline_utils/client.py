# udp_gb_server.py
'''服务端-UDP协议局域网广播'''

import socket

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)

PORT = 8081

network = '<broadcast>'

print(network)
s.sendto("hello,follow cat broadCast data!".encode('utf-8'), (network, PORT))