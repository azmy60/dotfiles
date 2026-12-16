#!/usr/bin/env node
import { spawn } from "node:child_process";
import { existsSync, readFileSync, readdirSync, watch } from "node:fs";
import { join, relative, sep } from "node:path";
import { fileURLToPath } from "node:url";

// ssh runs this same file to ask for the password, which is the dev default from install.dev.sh.
if (process.env.SSH_ASKPASS_REQUIRE) {
  console.log("123");
  process.exit();
}

const root = import.meta.dirname;
const configDir = join(root, ".config");

// eww forgets its variables on reload, and the home screen only fills them in when it opens.
const resyncUi = `
pkill -f empty-workspace-home.sh
eww close home menu >/dev/null 2>&1
hyprctl dispatch 'hl.dsp.exec_cmd("~/.config/eww/scripts/empty-workspace-home.sh")' >/dev/null`;

const reloads = {
  hypr: `hyprctl reload >/dev/null; hyprctl configerrors | sed '/^$/d'; ${resyncUi}`,
  eww: `eww reload; ${resyncUi}`,
  mako: "makoctl reload",
  ghostty: "pkill -USR2 ghostty",
  tmux: "if tmux has-session 2>/dev/null; then tmux source-file ~/.config/tmux/tmux.conf; fi",
};

const watched = new Set();
const pending = new Set();
let timer;
let running = false;

function log(message) {
  console.log(`[watch] ${message}`);
}

// Recursive fs.watch loses track of files that editors save by replacing, so watch each folder.
function watchDir(dir) {
  if (!watched.has(dir)) {
    watched.add(dir);
    const watcher = watch(dir, (_event, file) => {
      if (existsSync(dir)) {
        watchDir(dir);
      } else {
        forget();
      }
      const app = relative(configDir, join(dir, file ?? "")).split(sep)[0];
      if (app in reloads) {
        pending.add(app);
        schedule();
      }
    });
    const forget = () => {
      watcher.close();
      watched.delete(dir);
    };
    watcher.on("error", forget);
  }
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory()) {
      watchDir(join(dir, entry.name));
    }
  }
}

function schedule() {
  clearTimeout(timer);
  timer = setTimeout(reload, 150);
}

function reload() {
  if (running || pending.size === 0) {
    return;
  }
  running = true;
  const apps = [...pending];
  pending.clear();

  const ports = join(root, "data/quickemu.ports");
  const port = existsSync(ports) ? readFileSync(ports, "utf8").match(/^ssh,(\d+)/m)?.[1] : undefined;
  const ssh = spawn(
    "ssh",
    [
      "-p", port ?? "22220",
      // Every reinstall gives the VM a new host key.
      "-o", "StrictHostKeyChecking=no",
      "-o", "UserKnownHostsFile=/dev/null",
      "-o", "LogLevel=ERROR",
      "-o", "PubkeyAuthentication=no",
      "-o", "NumberOfPasswordPrompts=1",
      "-o", "ConnectTimeout=5",
      "azmy60@127.0.0.1",
      "bash -ls",
    ],
    {
      stdio: ["pipe", "inherit", "inherit"],
      env: { ...process.env, SSH_ASKPASS: fileURLToPath(import.meta.url), SSH_ASKPASS_REQUIRE: "force" },
    },
  );
  ssh.stdin.on("error", () => {});
  ssh.stdin.end(`
export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -1)
${apps.map((app) => reloads[app]).join("\n")}
exit 0
`);
  ssh.on("close", (code) => {
    log(code === 0 ? `reloaded ${apps.join(", ")}` : `couldn't reach the VM, skipped ${apps.join(", ")}`);
    running = false;
    reload();
  });
}

watchDir(configDir);
log("watching .config");
