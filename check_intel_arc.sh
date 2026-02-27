#!/bin/bash

# Script to check for Intel Arc GPU on Linux server
# Reference: https://dgpu-docs.intel.com/driver/client/overview.html

set -e

echo "=== Intel Arc GPU Detection Script ==="
echo ""

# Check if clinfo is installed
if ! command -v clinfo &> /dev/null; then
    echo "ERROR: clinfo is not installed"
    echo "Install it using:"
    echo "  Ubuntu/Debian: sudo apt-get install clinfo"
    echo "  RHEL/CentOS:   sudo yum install clinfo"
    echo "  Fedora:        sudo dnf install clinfo"
    exit 1
fi

echo "Checking for OpenCL devices..."
echo ""

# Get all device names
DEVICES=$(clinfo 2>/dev/null | grep "Device Name" || true)

if [ -z "$DEVICES" ]; then
    echo "No OpenCL devices found"
    exit 1
fi

echo "Found OpenCL devices:"
echo "$DEVICES"
echo ""

# Check specifically for Intel Arc GPUs
INTEL_ARC=$(echo "$DEVICES" | grep -i "intel" | grep -i "arc" || true)

if [ -n "$INTEL_ARC" ]; then
    echo "✓ Intel Arc GPU detected!"
    echo "$INTEL_ARC"
    echo ""

    # Show more detailed info about Intel devices
    echo "=== Detailed Intel Device Information ==="
    clinfo 2>/dev/null | grep -A 20 "Device Name.*Intel.*Arc" || true

    exit 0
else
    echo "✗ No Intel Arc GPU found"

    # Check if any Intel GPU exists
    INTEL_GPU=$(echo "$DEVICES" | grep -i "intel" || true)
    if [ -n "$INTEL_GPU" ]; then
        echo ""
        echo "Found other Intel GPU(s):"
        echo "$INTEL_GPU"
    fi

    exit 1
fi
