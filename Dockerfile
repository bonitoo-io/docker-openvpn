FROM alpine:3.23.8

LABEL maintainer="Bonitoo <ops@bonitoo.io>"

# OpenVPN is pinned: the image tag names its version, and a rebuild must not
# move it. The pin is fuzzy (~) so a package rebuild of the same version
# (-r1) still installs; Alpine keeps only the latest build. 2.6.x is the last
# 2.6 in Alpine; 3.24 ships 2.7. pamtester exists only in edge/testing.
ARG OPENVPN_VERSION=2.6.23
RUN echo "http://dl-cdn.alpinelinux.org/alpine/edge/testing/" >> /etc/apk/repositories && \
    apk add --update "openvpn~${OPENVPN_VERSION}" "openvpn-auth-pam~${OPENVPN_VERSION}" \
        iptables bash easy-rsa google-authenticator pamtester libqrencode && \
    ln -s /usr/share/easy-rsa/easyrsa /usr/local/bin && \
    rm -rf /tmp/* /var/tmp/* /var/cache/apk/* /var/cache/distfiles/*

ENV OPENVPN=/etc/openvpn
ENV EASYRSA=/usr/share/easy-rsa \
    EASYRSA_CRL_DAYS=3650 \
    EASYRSA_PKI=$OPENVPN/pki

VOLUME ["/etc/openvpn"]

EXPOSE 1194/udp
EXPOSE 1194/tcp

CMD ["ovpn_run"]

COPY ./bin /usr/local/bin
RUN chmod a+x /usr/local/bin/*

COPY ./otp/openvpn /etc/pam.d/

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD pgrep openvpn > /dev/null || exit 1
