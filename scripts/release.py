"""Plan the next automatic release."""

import argparse
import os
import re
import subprocess
from pathlib import Path

STABLE_TAG = re.compile(r"v?(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)")
NO_BUMP = "No conventional commits for your repository that required a bump."


def output(**values):
    with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as file:
        for key, value in values.items():
            file.write(f"{key}={value}\n")


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def plan_release(notes_file):
    last_commit_of_current_branch = git("rev-parse", "HEAD")

    # Skip a retry if this commit is already included in a stable release.
    if any(map(STABLE_TAG.fullmatch, git("tag", "--contains", last_commit_of_current_branch).splitlines())):
        output(released="false")

        return

    tags = git("tag", "--merged", last_commit_of_current_branch, "--sort=-version:refname").splitlines()

    previous = next(filter(STABLE_TAG.fullmatch, tags), None)

    if previous is None:
        tag = "0.1.0"

        changelog = ["cog", "changelog"]
    else:
        result = subprocess.run(
            ["cog", "bump", "--auto", "--dry-run"],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )

        print(result.stdout, end="")

        result.check_returncode()

        tag = next(filter(STABLE_TAG.fullmatch, result.stdout.splitlines()), None)

        if tag is None:
            if NO_BUMP in result.stdout:
                output(released="false")

                return

            raise SystemExit("Cocogitto did not return a stable release version.")

        changelog = ["cog", "changelog", f"{previous}..{last_commit_of_current_branch}"]

    notes_file.write_text(subprocess.check_output(changelog, text=True), encoding="utf-8")
    output(released="true", tag=tag, sha=last_commit_of_current_branch)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--notes", required=True, type=Path)

    plan_release(parser.parse_args().notes)


if __name__ == "__main__":
    main()
