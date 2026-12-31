# reverse-skill Quick Start and Community Issue Notes

## Project positioning

`reverse-skill` is a collection of reverse engineering and security research skills, rules, and tool documentation readable by AI clients, not a single executable application. Before use, confirm that you have explicit authorization for the analysis target, or are using a legitimate CTF, teaching, or test environment.

## Basic usage

First download the project:

    git clone https://github.com/zhaoxuya520/reverse-skill.git
    cd reverse-skill

Then give the project directory to your AI client as a workspace or documentation source. Core documents include:

- `RULES.md`: general rules and security boundaries.
- `skills/MASTER-ROUTING.md`: skill routing and task dispatch.
- `skills/*/SKILL.md`: skill descriptions for each specialty area.
- `docs/platforms/`: tool installation instructions for different operating systems.

This project stays client-neutral, so how OpenCode, Codex, Cursor, Claude Code, and other clients actually load it still follows each client's official documentation; do not assume one client's plugin or sync format applies to another client.

The most reliable general approach is to open the complete repository root directory as the workspace, rather than copying only the `skills/` subdirectory into the client. Confirm the client can read the root `AGENTS.md` / `RULES.md`, then run the platform-native `master-route`; if the client does not automatically load project rules, explicitly reference `RULES.md` and the target `SKILL.md` in the conversation.

## OpenCode, Codex, and sync issues

If the client shows `Not Synchronizable` or cannot sync, first confirm the workspace points to the complete repository root directory, file permissions allow reading, and the client supports that directory format. The most reliable alternative is to open the repository directly in the local workspace and explicitly reference the required rule or skill document in the conversation. If the problem still reproduces, include the client version, operating system, the full error message, and minimal reproduction steps in the report.

## AI refusing to process analysis requests

An AI's safety policy will not necessarily allow every operation just because "I am authorized" was added to a prompt. Only handle legitimately authorized targets, and avoid requesting unauthorized intrusion, credential theft, persistence, or destructive operations; you can limit requests to code comprehension, sample analysis, vulnerability remediation, CTF, or defensive verification. For a specific APK, website, or account, prepare a verifiable authorization scope and test environment first.

## Python tools and uv

Standalone command-line tools can use:

    uv tool install PACKAGE_NAME

Project dependencies instead use an isolated environment:

    uv venv
    uv pip install -r requirements.txt

Do not mechanically replace every `pip` string with `uv pip`; `python -m pip`, `pipx` bootstrap, and existing virtual environments each serve different purposes. If `uv` is not yet installed, use the operating system's package manager or an explicitly created virtual environment, and do not install security tools directly into the system-wide Python.

See [Installation and Download Security Guidelines](UV-AND-DOWNLOAD-SECURITY_zh.md) for fuller installation and archive safety guidance.

## ZIP antivirus flags and download safety

Reverse engineering tools may contain binaries, debuggers, packed files, or test data, and easily trigger heuristic antivirus detection. An antivirus warning does not prove something is safe, nor does it prove something is malicious. Do not disable antivirus software or blindly ignore warnings.

Before opening an archive, download it from the expected HTTPS repository or release page, verify the checksum or release digest (if provided), inspect the archive contents, and scan with up-to-date security software. Do not execute unknown binaries, scripts, or installers inside a file merely because the file downloaded successfully.

## Accounts, contributions, and underspecified reports

Comply with the terms of service of your AI client, GitHub, tool vendors, and the target environment. The repository itself cannot guarantee that third-party platforms will not restrict accounts, nor can it decide account policy for a platform. To contribute radare2 or another skill, first read `skills/CONTRIBUTING.md`, and submit a small, verifiable Pull Request.

Only issues containing the full error message, environment information, and reproduction steps are suitable for further fixing. For reports that only say "virus", "gaha", or "test", add the file name, download URL, scanning product, version, and reproduction method.

## External models and APIs

This repository does not build in, proxy, or resell the Grok/xAI API, and does not collect or distribute Grok API keys. Models and API endpoints are configured by the user in the chosen AI client or provider; when using a third-party forwarding service, verify the provider, data-processing terms, and key risks yourself.
