import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { dirname, join, resolve } from "node:path";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const python = join(
  root,
  ".venv",
  process.platform === "win32" ? "Scripts/python.exe" : "bin/python",
);
const result = spawnSync(
  python,
  [join(root, "scripts/export_client_config.py")],
  {
    cwd: root,
    stdio: "inherit",
    shell: false,
  },
);
if (result.error) {
  process.stderr.write(
    "Create the project Python environment and install apps/api before building clients.\n",
  );
}
process.exitCode = result.status ?? 1;
