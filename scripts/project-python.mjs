import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { dirname, join, resolve } from "node:path";

/** Project root and the .venv interpreter that reads the root .env. */
export const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const python = join(
  root,
  ".venv",
  process.platform === "win32" ? "Scripts/python.exe" : "bin/python",
);

/** Runs scripts/export_client_config.py with `args`; exits the process on failure. */
export function runExport(args = [], stdio = "inherit") {
  const result = spawnSync(
    python,
    [join(root, "scripts/export_client_config.py"), ...args],
    { cwd: root, stdio, shell: false, encoding: "utf-8" },
  );
  if (result.error || result.status !== 0) {
    process.stderr.write(
      "Create the project Python environment and install apps/api before building clients.\n",
    );
    process.exit(result.status ?? 1);
  }
  return result;
}
