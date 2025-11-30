FROM debian:stable

# Install packages and cleanup
RUN apt update -y && \
    apt install -y \
        vim \
        git \
        python3 \
        python3-pip \
        pipx \
        python3.13-venv \
        procps \
        bind9-dnsutils \
        iproute2 \
        iputils-ping \
        tcpdump \
        curl \
        python-is-python3 \
        proxychains4 && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

# Install pentesting tools via pipx
RUN pipx ensurepath && \
    pipx install git+https://github.com/dirkjanm/BloodHound.py.git@bloodhound-ce && \
    pipx install git+https://github.com/ly4k/Certipy && \
    pipx install git+https://github.com/fortra/impacket && \
    pipx install git+https://github.com/garrettfoster13/sccmhunter

# Install tools without setup.py (clone + venv + wrapper)
RUN git clone https://github.com/MorDavid/NetworkHound /tools/NetworkHound && \
    python3 -m venv /tools/NetworkHound/venv && \
    /tools/NetworkHound/venv/bin/pip install -r /tools/NetworkHound/requirements.txt && \
    echo '#!/bin/bash\n/tools/NetworkHound/venv/bin/python /tools/NetworkHound/NetworkHound.py "$@"' > /usr/local/bin/networkhound && \
    chmod +x /usr/local/bin/networkhound

# Setup working directory
RUN mkdir -p /work
WORKDIR /work

# Copy entrypoint script
COPY --chmod=755 entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["sleep", "infinity"]

