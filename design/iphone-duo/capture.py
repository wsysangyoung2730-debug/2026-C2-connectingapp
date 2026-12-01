"""Capture the app's DEBUG fixtures from the actual active simulator display.
Set the Duo pose/orientation in Device Hub first. No live accounts are used.
"""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import time

parser = argparse.ArgumentParser()
parser.add_argument('device', help='Dedicated simulator UDID')
parser.add_argument('display', choices=['inner', 'outer'])
parser.add_argument('--screens', nargs='+', default=['home', 'envelope', 'interests', 'journal', 'discover', 'conversations', 'chat'])
args = parser.parse_args()
root = Path(__file__).resolve().parent
output = root / 'raw' / args.display
output.mkdir(parents=True, exist_ok=True)
env = dict(os.environ, DEVELOPER_DIR='/Applications/Xcode.app/Contents/Developer')
def sim(*arguments):
    subprocess.run(['xcrun', 'simctl', *arguments], check=True, env=env)

# IDs verified with `simctl io <UDID> enumerate` for the iOS 27.1 Duo runtime.
display = '3' if args.display == 'inner' else '1'
expected = (2007, 2853) if args.display == 'inner' else (1398, 2034)
sim('status_bar', args.device, 'override', '--time', '9:41', '--dataNetwork', 'wifi',
    '--wifiMode', 'active', '--wifiBars', '3', '--batteryState', 'charged', '--batteryLevel', '100')
for screen in args.screens:
    sim('launch', '--terminate-running-process', args.device, 'com.Tom.C2-connecting-app',
        '-naldam-ui-testing', '-naldam-seeded-ui', '-naldam-store-screenshot', f'-naldam-screen={screen}')
    time.sleep(5)
    path = output / f'{screen}.png'
    sim('io', args.device, 'screenshot', f'--display={display}', str(path))
    size = struct.unpack('>II', path.read_bytes()[16:24])
    if size != expected:
        raise ValueError(f'Rotate {args.display} to portrait: expected {expected}, got {size}')
    print(f'Captured {args.display}/{screen}: {size}', flush=True)
