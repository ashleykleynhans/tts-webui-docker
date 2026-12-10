#!/usr/bin/env bash
# The launcher stops its engines when it gets a signal; fuser -k is the last
# resort for a launcher that did not shut down cleanly.
fuser -k 7770/tcp
fuser -k 7778/tcp
fuser -k 7999/tcp
