#!/bin/sh
# Fail if swift-format would change anything or reports a style problem.
set -eu
cd "$(dirname "$0")/.."
swift format lint --strict --recursive Sources Tests Package.swift
