ARG BUILD_FROM=ghcr.io/home-assistant/aarch64-base:3.20
FROM $BUILD_FROM
# light: Python and requests only (Home Assistant does the switching), nothing compiled on the Pi
RUN apk add --no-cache python3 py3-requests curl
COPY run.sh /run.sh
RUN chmod a+x /run.sh
CMD [ "/run.sh" ]
