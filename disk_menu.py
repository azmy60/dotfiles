import json
import sys

# Pinned to archinstall 4.5, the version on the 2026.11.01 ISO; these are its internals.
from archinstall.lib.disk.disk_menu import DiskLayoutConfigurationMenu
from archinstall.lib.models.device import DiskLayoutConfiguration
from archinstall.tui.components import tui

config_path = sys.argv[1]
with open(config_path) as f:
    config = json.load(f)

preset = DiskLayoutConfiguration.parse_arg(config["disk_config"])


async def show():
    return await DiskLayoutConfigurationMenu(preset).show()


disk_config = tui.run(show)
if disk_config is None:
    sys.exit("No disk layout chosen.")

config["disk_config"] = disk_config.json()
with open(config_path, "w") as f:
    json.dump(config, f, indent=4)
