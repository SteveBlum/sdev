FROM opensuse/tumbleweed@sha256:a24777826f97cb223f1ed1fdf01295c5e25bb54c0a1582180f27cfd8d0d7dfff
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
