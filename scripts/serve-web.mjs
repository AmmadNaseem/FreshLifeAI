// Starts `ng serve` on FRESHLIFE_WEB_DEV_HOST:FRESHLIFE_WEB_DEV_PORT from the root .env.
import { spawn } from "node:child_process";
import { join } from "node:path";
import { root, runExport } from "./project-python.mjs";

const { web_host: host, web_port: port } = JSON.parse(
  runExport(["--dev"], ["ignore", "pipe", "inherit"]).stdout,
);
const web = join(root, "apps/web");
const ng = join(web, "node_modules/@angular/cli/bin/ng.js");
const server = spawn(
  process.execPath,
  [
    ng,
    "serve",
    "--host",
    host,
    "--port",
    String(port),
    "--proxy-config",
    "proxy.conf.json",
    ...process.argv.slice(2),
  ],
  { cwd: web, stdio: "inherit", shell: false },
);
server.on("exit", (code) => {
  process.exitCode = code ?? 1;
});
