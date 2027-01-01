FROM dockershelf/python:3.12
LABEL maintainer="Luis Alejandro Martínez Faneyth <luis@luisalejandro.org>"

ARG UID=1000
ARG GID=1000

RUN apt-get update && apt-get install -y --no-install-recommends \
    sudo python3-venv python3-pip bundler libatomic1 \
    && rm -rf /var/lib/apt/lists/*

ADD requirements.txt requirements-dev.txt /root/
RUN python3 -m pip install --break-system-packages --ignore-installed -r /root/requirements.txt -r /root/requirements-dev.txt
RUN rm -rf /root/requirements.txt /root/requirements-dev.txt

RUN EXISTUSER=$(getent passwd | awk -F':' '$3 == '$UID' {print $1}') && \
    [ -n "${EXISTUSER}" ] && userdel ${EXISTUSER} || true

RUN EXISTGROUP=$(getent group | awk -F':' '$3 == '$GID' {print $1}') && \
    [ -n "${EXISTGROUP}" ] && groupdel ${EXISTGROUP} || true

RUN groupadd -g "${GID}" dockershelf || true
RUN useradd -u "${UID}" -g "${GID}" -ms /bin/bash dockershelf
RUN echo "dockershelf ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/dockershelf

USER dockershelf

RUN mkdir -p /home/dockershelf/app /home/dockershelf/.cache/pip

WORKDIR /home/dockershelf/app

CMD ["tail", "-f", "/dev/null"]
