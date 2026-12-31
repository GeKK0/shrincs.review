// Zero-heavy-import CLI usage & flag preflight (#190105), used before validation slot acquisition or heavy imports.
export const CLI_USAGE = `Usage: bun checker/src/cli.ts <command> [options]

Commands:
  validate [repoRoot] [--json] [--quiet-flags] [--implementer-context=<file>] [--changed[=<base>]] [--path=<path>]
  derive [repoRoot]
  lint-pr-body <file> [repoRoot] [--json]
  presubmit --title=<PR title> --body=<PR body file> [--branch=<branch>] [--base=<ref>] [--kind=<task kind>] [--validate] [repoRoot] [--json]
  rank-graveyard [repoRoot] [--strata=<list>] [--limit=<n>] [--jsonl] [--shards]
  atlas [repoRoot] [--stratum=<stratum>] [--shards]

Options:
  -h, --help    Show this usage message and exit 0`;

const KNOWN_COMMANDS = new Set(["validate", "derive", "lint-pr-body", "presubmit", "rank-graveyard", "atlas"]);

function isValidateFlag(arg: string): boolean {
  return (
    arg === "--json" ||
    arg === "--quiet-flags" ||
    arg === "--changed" ||
    arg.startsWith("--changed=") ||
    arg === "--path" ||
    arg.startsWith("--path=") ||
    arg.startsWith("--implementer-context=")
  );
}

function isKnownFlagForCommand(cmd: string, arg: string, hasValidate: boolean): boolean {
  switch (cmd) {
    case "validate":
      return isValidateFlag(arg);
    case "derive":
      return false;
    case "lint-pr-body":
      return arg === "--json";
    case "presubmit":
      return (
        arg === "--validate" ||
        arg === "--json" ||
        arg.startsWith("--title=") ||
        arg.startsWith("--body=") ||
        arg.startsWith("--branch=") ||
        arg.startsWith("--base=") ||
        arg.startsWith("--kind=") ||
        (hasValidate && isValidateFlag(arg))
      );
    case "rank-graveyard":
      return arg === "--jsonl" || arg === "--shards" || arg.startsWith("--strata=") || arg.startsWith("--limit=");
    case "atlas":
      return arg === "--shards" || arg.startsWith("--stratum=");
    default:
      return false;
  }
}

export interface CliPreflightResult {
  code: 0 | 2;
  stream: "stdout" | "stderr";
  text: string;
}

/**
 * Fast-path `--help`/`-h` (exit 0) and unknown leading/command flags (exit 2) before acquiring a validation slot
 * or importing heavy checker modules. Unknown positional commands fall through to `runCli`.
 */
export function checkCliPreflight(args: readonly string[]): CliPreflightResult | undefined {
  if (args.some((a) => a === "--help" || a === "-h")) {
    return { code: 0, stream: "stdout", text: CLI_USAGE };
  }
  const first = args[0];
  if (first !== undefined && first.startsWith("-")) {
    if (!isValidateFlag(first)) {
      return { code: 2, stream: "stderr", text: `unknown flag: ${first}\n\n${CLI_USAGE}` };
    }
    for (const arg of args) {
      if (arg.startsWith("-") && !isValidateFlag(arg)) {
        return { code: 2, stream: "stderr", text: `unknown flag: ${arg}\n\n${CLI_USAGE}` };
      }
    }
    return undefined;
  }
  const cmd = first ?? "validate";
  if (!KNOWN_COMMANDS.has(cmd)) return undefined;
  const hasValidate = args.includes("--validate");
  for (let i = 1; i < args.length; i++) {
    const arg = args[i]!;
    if (arg.startsWith("-") && !isKnownFlagForCommand(cmd, arg, hasValidate)) {
      return { code: 2, stream: "stderr", text: `unknown flag for ${cmd}: ${arg}\n\n${CLI_USAGE}` };
    }
  }
  return undefined;
}
