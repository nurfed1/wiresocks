FROM debian:stable

RUN apt update  -y
RUN apt install -y vim git python3 python3-pip pipx python3.13-venv procps bind9 iproute2 iputils-ping dnsutils tcpdump curl python-is-python3 proxychains4

RUN mkdir /tools
WORKDIR /tools

# git clone https://github.com/MorDavid/NetworkHound
# cd NetworkHound
# python -m venv venv 
# source venv/bin/activate
# pip install -r requirements.txt

# git clone https://github.com/dirkjanm/BloodHound.py.git
# cd BloodHound.py
# git switch bloodhound-ce
# pip install .
run pipx ensurepath
RUN pipx install git+https://github.com/dirkjanm/BloodHound.py.git@bloodhound-ce
RUN pipx install git+https://github.com/ly4k/Certipy
RUN pipx install git+https://github.com/fortra/impacket

RUN mkdir /work
WORKDIR /work

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["sleep", "infinity"]

