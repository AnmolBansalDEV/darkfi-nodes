#!/bin/sh
awk '/^\[/ { group = $0; next } group == "[darkirc]" && NF { print $1 }' hosts
