FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y openssh-server sudo curl wget git nano vim netcat-openbsd python3 && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /run/sshd

RUN useradd -m -s /bin/bash user && \
    echo 'user:password123' | chpasswd && \
    usermod -aG sudo user && \
    echo 'user ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# SSH config — listen on 22 (Render TCP) and allow password auth
RUN sed -i 's/^#Port 22/Port 22/' /etc/ssh/sshd_config && \
    sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    echo "PermitRootLogin no" >> /etc/ssh/sshd_config && \
    echo "UsePAM yes" >> /etc/ssh/sshd_config

# Health check HTTP server script (Render requires HTTP on $PORT)
RUN echo '#!/bin/bash\n\
while true; do\n\
  echo -e "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK" | nc -l -p ${PORT:-8080} -q 1\n\
done' > /usr/local/bin/healthcheck.sh && chmod +x /usr/local/bin/healthcheck.sh

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 22
EXPOSE 8080

CMD ["/start.sh"]
