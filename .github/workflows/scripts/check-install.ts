// Checks the result of the action from a later step: it installed the
// requested version, `sentry` on PATH runs and prints that version, and
// `sentry-cli` is either absent or the v4 binary under that name, which
// prints the rename message and exits 1.

interface ExecOutput {
  exitCode: number;
  stdout: string;
  stderr: string;
}

interface Exec {
  getExecOutput(
    command: string,
    args?: string[],
    options?: { ignoreReturnCode?: boolean },
  ): Promise<ExecOutput>;
}

interface Io {
  which(tool: string, check?: boolean): Promise<string>;
}

interface Core {
  info(message: string): void;
}

export async function checkInstall({
  exec,
  io,
  core,
  requested,
  installed,
  expectShim,
}: {
  exec: Exec;
  io: Io;
  core: Core;
  requested: string;
  installed: string;
  expectShim: boolean;
}): Promise<void> {
  if (requested !== "latest" && installed !== requested) {
    throw new Error(`Requested ${requested}, the action installed "${installed}"`);
  }
  const { stdout } = await exec.getExecOutput("sentry", ["--version"]);
  if (stdout.trim() !== installed) {
    throw new Error(`sentry --version printed "${stdout.trim()}", expected "${installed}"`);
  }

  const shim = await io.which("sentry-cli", false);
  if (!expectShim) {
    if (shim) {
      throw new Error(`Expected no sentry-cli on PATH, found ${shim}`);
    }
    core.info("No sentry-cli on PATH, as expected");
    return;
  }
  if (!shim) {
    throw new Error("Expected sentry-cli on PATH, found none");
  }

  const result = await exec.getExecOutput("sentry-cli", ["--version"], {
    ignoreReturnCode: true,
  });
  if (result.exitCode !== 1 || !result.stderr.includes("sentry-cli is now sentry")) {
    throw new Error(
      `Expected sentry-cli to print the rename message and exit 1, got exit ${result.exitCode}`,
    );
  }
  core.info("sentry-cli prints the rename message, as expected");
}
