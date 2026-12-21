# Container definition
#
# Copyright (c) 2021 Red Hat, Inc.
# This program and the accompanying materials are made
# available under the terms of the Eclipse Public License 2.0
# which is available at https://www.eclipse.org/legal/epl-2.0/
#
# SPDX-License-Identifier: EPL-2.0
#
# Contributors:
#   Red Hat, Inc. - initial implementation
#
# Container to build and test Eclipse Che documentation

# Require podman to run ccutil
FROM quay.io/podman/stable:latest

# Require superuser privileges to install packages
USER root

EXPOSE 4000
EXPOSE 35729

LABEL \
    description="Tools to build Eclipse Che documentation." \
    io.k8s.display-name="che-docs" \
    license="Eclipse Public License - v 2.0" \
    maintainer="Red Hat, Inc." \
    name="eclipse/che-docs" \
    source="https://github.com/eclipse-chhe/che-docs/blob/main/Containerfile" \
    summary="Tools to build Eclipse Che documentation" \
    URL="quay.io/eclipse/che-docs" \
    vendor="Eclipse Che documentation team" \
    version="2022.11"

# Install system packages
RUN set -x \
    && dnf install --assumeyes --quiet \
    ShellCheck \
    bash \
    curl \
    file \
    findutils \
    gcc \
    git-core \
    graphviz \
    grep \
    jq \
    nodejs \
    python3-pip \
    rsync \
    shyaml \
    tar \
    tox \
    tree \
    unzip \
    wget \
    which \
    && dnf clean all --quiet \
    && dot -v \
    && node --version

# Install lychee from GitHub releases (link checker, replaces the abandoned htmltest)
ENV LYCHEE_VERSION=0.24.2
RUN set -x \
    && wget -q "https://github.com/lycheeverse/lychee/releases/download/lychee-v${LYCHEE_VERSION}/lychee-x86_64-unknown-linux-musl.tar.gz" -O /tmp/lychee.tar.gz \
    && tar -xzf /tmp/lychee.tar.gz -C /usr/local/bin --strip-components=1 lychee-x86_64-unknown-linux-musl/lychee \
    && rm /tmp/lychee.tar.gz \
    && lychee --version

# Install vale from GitHub releases (the COPR repo lags behind upstream)
ENV VALE_VERSION=3.17.1
RUN set -x \
    && wget -q "https://github.com/errata-ai/vale/releases/download/v${VALE_VERSION}/vale_${VALE_VERSION}_Linux_64-bit.tar.gz" -O /tmp/vale.tar.gz \
    && tar -xzf /tmp/vale.tar.gz -C /usr/local/bin vale \
    && rm /tmp/vale.tar.gz \
    && vale --version

# Install Python packages
RUN set -x \
    && pip3 install --no-cache-dir --no-input --quiet \
    diagrams \
    yq \
    && yq --version

# WORKDIR is a Node.js prerequisite
WORKDIR /tmp
# Avoid error: Local gulp not found in /projects
ENV NODE_PATH="/usr/local/lib/node_modules/"
# Install Node.js packages, one by one to avoid timeouts
RUN set -x \
    && npm install --no-save --global @antora/assembler@1.0.0-beta.14 \
    && npm install --no-save --global @antora/cli \
    && npm install --no-save --global @antora/collector-extension \
    && npm install --no-save --global @antora/lunr-extension \
    && npm install --no-save --global @antora/pdf-extension@1.0.0-beta.14 \
    && npm install --no-save --global @antora/site-generator \
    && npm install --no-save --global asciidoctor-emoji \
    && npm install --no-save --global asciidoctor-kroki \
    && npm install --no-save --global gulp gulp-cli gulp-connect \
    && npm install --no-save --global js-yaml \
    && npm install --no-save --global asciidoctor \
    && which antora \
    && antora --version \
    && rm /tmp/* --recursive --force

VOLUME /projects
WORKDIR /projects

# Pulling an image requires to be the podman user
#USER podman
# Pull the ccutil image (doesn't work when building on Quay)
#RUN podman pull quay.io/ivanhorvath/ccutil:amazing

# Test that binaries are available
RUN set -x \
    && antora --version \
    && asciidoctor --version \
    && bash --version \
    && curl --version \
    && git --version \
    && gulp --version \
    && lychee --version \
    && jq --version \
    && pip3 freeze \
    && vale --version \
    && yq --version
