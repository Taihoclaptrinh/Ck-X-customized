# Use a minimal Alpine Linux base image
FROM alpine:latest

# Install OpenSSH server
RUN apk add --no-cache openssh openrc

# Create candidate user
RUN adduser -D candidate

# Configure SSH for password authentication
RUN echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config
RUN echo "StrictHostKeyChecking no" >> /etc/ssh/ssh_config
RUN echo "UserKnownHostsFile=/dev/null" >> /etc/ssh/ssh_config

# Copy the MOTD file
COPY motd /etc/motd

COPY start.sh /usr/local/bin/start.sh

# Expose SSH port
EXPOSE 22

# Start SSH daemon when the container runs
CMD ["sh", "/usr/local/bin/start.sh"]
