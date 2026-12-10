FROM opensuse/tumbleweed@sha256:f4337be3a37b042178fa63ac5355959194b1094e616fcd52b7f2211556238b70
LABEL maintainer="Steve Blum"
LABEL description="My personal development envionment"

WORKDIR /root/workspace

# Set environment variables
ENV LANG=en_US.UTF-8
ENV EDITOR=nvim
ENV PIPX_HOME=/root/.pipx
ENV NPM_CONFIG_PREFIX=/root/.npm
ENV NPM_CONFIG_USERCONFIG=/root/.npmrc.host
ENV PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:${PATH}"

# Install only what's needed to run the ansible setup
RUN zypper ref && zypper in -y \
    python313 \
    ansible \
    && zypper clean -a

COPY files/ansible/ /root/ansible/

# Copy and prepare scripts
COPY files/*.sh /
RUN chmod +x /*.sh
COPY files/supervisord.conf /etc/supervisord.conf
RUN mkdir -p /var/log /var/run && chmod 755 /var/log /var/run

RUN ansible-playbook -i /root/ansible/inventory.ini /root/ansible/build.yml

ENTRYPOINT ["/start.sh"]
