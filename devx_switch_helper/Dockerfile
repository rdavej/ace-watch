ARG BUILD_FROM
FROM $BUILD_FROM
RUN apk add --no-cache python3 py3-pip py3-requests py3-cryptography curl \
 && pip3 install --no-cache-dir --break-system-packages tinytuya
COPY run.sh /run.sh
RUN chmod a+x /run.sh
CMD [ "/run.sh" ]
