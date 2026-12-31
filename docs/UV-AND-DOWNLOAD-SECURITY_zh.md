# Installation and Download Security Guidelines

## Prefer uv for managing Python environments

Standalone command-line tools can be installed with `uv tool install <package>`. For project dependencies, first create a virtual environment:

    uv venv
    uv pip install -r requirements.txt

Do not mechanically replace every `pip` command. `uv pip` is suitable for an established virtual environment, while standalone CLI tools are usually better suited to `uv tool install`. To improve reproducibility, pin dependency versions or commit a lock file where possible.

## Handling downloaded archives safely

Reverse engineering and security testing tools may contain binaries, debuggers, packed files, or security test data, so they easily trigger heuristic antivirus detection. An antivirus warning does not prove something is safe, nor does it prove something is malicious.

Do not disable antivirus software or blindly ignore warnings. Before opening an archive, confirm the file comes from the expected HTTPS repository or release page; if a checksum or release digest is available, compare it first; then inspect the archive contents and scan with up-to-date security software. Do not execute unknown binaries, scripts, or installers inside a file merely because the file downloaded successfully.
