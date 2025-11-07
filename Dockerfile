# syntax=docker/dockerfile:1.6

ARG OPENMETADATA_VERSION=1.10.4
ARG DOCS_REPO=https://github.com/open-metadata/docs.git
ARG DOCS_REF=main
ARG DOCS_PATH=/opt/openmetadata/docs

FROM alpine/git:2.45.2 AS docs
ARG DOCS_REPO
ARG DOCS_REF
RUN git clone --depth 1 --branch "${DOCS_REF}" "${DOCS_REPO}" /tmp/docs

FROM openmetadata/server:${OPENMETADATA_VERSION}
ARG OPENMETADATA_VERSION
ARG DOCS_PATH
LABEL org.opencontainers.image.title="OpenMetadata with Docs" \
      org.opencontainers.image.description="Custom OpenMetadata server image that vendors the docs repository for offline access." \
      org.opencontainers.image.version="${OPENMETADATA_VERSION}" \
      org.opencontainers.image.source="https://github.com/open-metadata/docs"

USER root
RUN mkdir -p "${DOCS_PATH}"
COPY --from=docs /tmp/docs "${DOCS_PATH}"
RUN chown -R openmetadata:openmetadata "${DOCS_PATH}"
ENV OPENMETADATA_DOCS_PATH="${DOCS_PATH}"
USER openmetadata
