#!/usr/bin/env sh
#
# Copyright (c) 2022 Red Hat, Inc.
# This program and the accompanying materials are made
# available under the terms of the Eclipse Public License 2.0
# which is available at https://www.eclipse.org/legal/epl-2.0/
#
# SPDX-License-Identifier: EPL-2.0
#

# Fail on errors
set -ex
umask 002
CI=true antora generate antora-playbook-for-development.yml --stacktrace --log-failure-level=error
# Internal links must be valid; external links are advisory (htmltest parity: IgnoreExternalBrokenLinks)
lychee --config .lychee.toml --offline --include-fragments 'build/site/**/*.html'
# Advisory external check: soften only the "broken links found" exit code (2).
# Any other failure (config error, invocation error) still fails the build.
lychee --config .lychee.toml 'build/site/**/*.html' && advisory_status=0 || advisory_status=$?
if [ "$advisory_status" -eq 2 ]; then
    echo "WARNING: broken external links found (advisory, see report above)"
elif [ "$advisory_status" -ne 0 ]; then
    exit "$advisory_status"
fi
