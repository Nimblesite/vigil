#!/usr/bin/env python3
"""[UI-HOST-SIMULATOR-MEMORY] Select an explicit runtime with real memory-warning storage."""
import json
import os
from pathlib import Path
import subprocess

RECOVERY = ('Simulator runtime storage is unavailable. Restart a test simulator, '
            'or set VIGIL_SIMULATOR to a healthy booted iPhone, then retry.')


def simctl(*arguments):
    return subprocess.check_output(['xcrun', 'simctl', *arguments], text=True,
                                   stderr=subprocess.PIPE, timeout=120).strip()


def healthy(target):
    try:
        marker = simctl('getenv', target, 'SIMULATOR_MEMORY_WARNINGS')
        return bool(marker) and Path(marker).is_file()
    except (subprocess.SubprocessError, OSError):
        return False


def verified(target):
    if not healthy(target):
        raise RuntimeError(RECOVERY)
    return target


def iphones():
    groups = json.loads(simctl('list', 'devices', 'available', '-j'))['devices']
    return [item for devices in groups.values() for item in devices
            if item.get('isAvailable') and ('iphone' in item.get('name', '').lower()
            or 'iphone' in item.get('deviceTypeIdentifier', '').lower())]


def selected():
    requested = os.environ.get('VIGIL_SIMULATOR', '')
    if requested and requested != 'booted':
        return verified(requested)
    devices = iphones()
    booted = [item for item in devices if item['state'] == 'Booted']
    for item in booted:
        if healthy(item['udid']):
            return item['udid']
    if booted or not devices:
        raise RuntimeError(RECOVERY)
    target = devices[0]['udid']
    simctl('boot', target)
    simctl('bootstatus', target, '-b')
    return verified(target)


if __name__ == '__main__':
    try:
        print(selected())
    except (subprocess.SubprocessError, OSError, ValueError, KeyError, RuntimeError):
        raise SystemExit(RECOVERY) from None
