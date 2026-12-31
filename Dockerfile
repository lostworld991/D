FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y \
    openssh-server sudo curl wget git nano vim python3 python3-pip \
    build-essential unzip tar xz-utils ca-certificates gnupg lsb-release \
    htop tmux screen jq ripgrep fzf zsh && \
    rm -rf /var/lib/apt/lists/*

# Install Node.js 22
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Install OpenCode latest
RUN npm install -g opencode-ai@latest 2>&1 || true

# Install Bun
RUN curl -fsSL https://bun.sh/install | bash && \
    ln -s /root/.bun/bin/bun /usr/local/bin/bun || true

# Install uv (Python package manager)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    ln -s /root/.cargo/bin/uv /usr/local/bin/uv 2>/dev/null || \
    ln -s /root/.local/bin/uv /usr/local/bin/uv 2>/dev/null || true

RUN mkdir -p /run/sshd

RUN useradd -m -s /bin/bash user && \
    echo 'user:password123' | chpasswd && \
    usermod -aG sudo user && \
    echo 'user ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# SSH config
RUN sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    echo "PermitRootLogin no" >> /etc/ssh/sshd_config && \
    echo "UsePAM yes" >> /etc/ssh/sshd_config && \
    echo "KbdInteractiveAuthentication yes" >> /etc/ssh/sshd_config

# Inject SSH public key
RUN mkdir -p /home/user/.ssh && \
    echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINXtHi5inMBvA+vNYt9Xhxyiyg1b9+OgZ5ZgN9Zg9IEp termius-render-new" \
    > /home/user/.ssh/authorized_keys && \
    chmod 700 /home/user/.ssh && \
    chmod 600 /home/user/.ssh/authorized_keys && \
    chown -R user:user /home/user/.ssh

# Copy OpenCode binaries to user home so they persist
RUN cp -r /root/.bun /home/user/.bun 2>/dev/null || true && \
    chown -R user:user /home/user/.bun 2>/dev/null || true

EXPOSE 10000

CMD ["/usr/sbin/sshd", "-D", "-e", "-p", "10000"]
