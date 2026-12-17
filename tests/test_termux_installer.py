"""Exercise the Termux script without network, pkg, pip or device access."""

from pathlib import Path
import os
import shutil
import subprocess

import pytest


INSTALLER = Path(__file__).resolve().parents[1] / "packaging/termux/install.sh"
BASH = shutil.which("bash")
GIT = shutil.which("git")
MV = shutil.which("mv")


def executable(path, text):
    path.write_text(text)
    path.chmod(0o700)


@pytest.fixture
def termux(tmp_path):
    home = tmp_path / "home with spaces"
    home.mkdir()
    mockbin = tmp_path / "mockbin"
    mockbin.mkdir()
    for name in ("pkg", "pip", "pip3", "uv"):
        executable(mockbin / name, "#!/bin/sh\nexit 0\n")
    executable(
        mockbin / "git",
        f"#!{BASH}\n" + r'''
set -eu
test "$1" = clone
printf '%s\n' "$@" > "$HOME/clone-args"
test "$MOCK_CLONE" != fail || exit 42
target="${!#}"
mkdir -p "$target"
if [ "$MOCK_CLONE" = good ]; then
    mkdir -p "$target/aicoder"
    printf 'print("new source")\n' > "$target/aicoder/__main__.py"
fi
''',
    )
    executable(
        mockbin / "mv",
        f"#!{BASH}\n" + r'''
set -eu
target="${!#}"
if [ "$MOCK_MOVE" = source ] &&
    [ "$target" = "$HOME/.local/lib/aicoder-src" ] &&
    [[ "$*" == */candidate* ]]; then
    exit 43
fi
if { [ "$MOCK_MOVE" = wrapper ] || [ "$MOCK_MOVE" = rollback ]; } &&
    [ "$target" = "$HOME/.local/bin/aicoder" ]; then
    exit 44
fi
if [ "$MOCK_MOVE" = rollback ] &&
    [ "$target" = "$HOME/.local/lib/aicoder-src" ] &&
    [[ "$*" == */previous-source* ]]; then
    exit 45
fi
exec "$REAL_MV" "$@"
''',
    )
    env = {
        "HOME": str(home),
        "PATH": os.pathsep.join((str(mockbin), os.defpath)),
        "REAL_MV": MV,
        "AICODER_REF": "release-for-test",
    }
    return home, env


def run_install(termux, *, clone="good", move="good"):
    _, env = termux
    return subprocess.run(
        [BASH, str(INSTALLER)],
        env={**env, "MOCK_CLONE": clone, "MOCK_MOVE": move},
        text=True,
        capture_output=True,
        check=False,
    )


def old_dirty_install(home):
    source = home / ".local/lib/aicoder-src"
    (source / "aicoder").mkdir(parents=True)
    module = source / "aicoder/__main__.py"
    module.write_text('print("original source")\n')
    subprocess.run([GIT, "init", "-q", str(source)], check=True)
    subprocess.run([GIT, "-C", str(source), "add", "aicoder/__main__.py"], check=True)
    subprocess.run(
        [
            GIT, "-C", str(source), "-c", "user.name=Installer Test",
            "-c", "user.email=installer-test@example.invalid", "commit", "-qm", "base",
        ],
        check=True,
    )
    module.write_text('print("local edit")\n')
    (source / "local-note").write_text("untracked\n")
    wrapper = home / ".local/bin/aicoder"
    wrapper.parent.mkdir(parents=True)
    executable(wrapper, "#!/bin/sh\necho old-wrapper\n")
    return source, wrapper


def assert_dirty_source(source):
    assert (source / "local-note").read_text() == "untracked\n"
    assert (source / "aicoder/__main__.py").read_text() == 'print("local edit")\n'
    result = subprocess.run(
        [GIT, "-C", str(source), "status", "--porcelain"],
        check=True, text=True, capture_output=True,
    )
    assert result.stdout.splitlines() == [" M aicoder/__main__.py", "?? local-note"]


def test_termux_first_install_builds_working_wrapper(termux):
    home, env = termux
    result = run_install(termux)
    assert result.returncode == 0, result.stderr
    assert "release-for-test" in (home / "clone-args").read_text().splitlines()
    wrapper = home / ".local/bin/aicoder"
    assert os.access(wrapper, os.X_OK)
    run = subprocess.run([BASH, str(wrapper)], env=env, text=True, capture_output=True)
    assert run.returncode == 0, run.stderr
    assert run.stdout == "new source\n"
    assert not list((home / ".local/lib").glob(".aicoder-update.*"))


@pytest.mark.parametrize(("clone", "move", "code"), [
    ("fail", "good", 42),
    ("invalid", "good", 1),
    ("good", "source", 43),
    ("good", "wrapper", 44),
])
def test_termux_failed_update_preserves_dirty_install(termux, clone, move, code):
    home, _ = termux
    source, wrapper = old_dirty_install(home)
    previous_wrapper = wrapper.read_bytes()
    result = run_install(termux, clone=clone, move=move)
    assert result.returncode == code, result.stderr
    assert_dirty_source(source)
    assert wrapper.read_bytes() == previous_wrapper
    assert os.access(wrapper, os.X_OK)
    assert not list(source.parent.glob(".aicoder-update.*"))


def test_termux_success_preserves_dirty_install_as_backup(termux):
    home, _ = termux
    source, wrapper = old_dirty_install(home)
    old_wrapper = wrapper.read_bytes()
    result = run_install(termux)
    assert result.returncode == 0, result.stderr
    assert (source / "aicoder/__main__.py").read_text() == 'print("new source")\n'
    backups = list(source.parent.glob(".aicoder-update.*/previous-source"))
    assert len(backups) == 1
    assert_dirty_source(backups[0])
    assert (backups[0].parent / "previous-wrapper").read_bytes() == old_wrapper
    assert str(backups[0]) in result.stdout


def test_termux_failed_rollback_retains_recoverable_backup(termux):
    home, _ = termux
    source, wrapper = old_dirty_install(home)
    old_wrapper = wrapper.read_bytes()
    result = run_install(termux, move="rollback")
    assert result.returncode != 0
    assert not source.exists()
    assert wrapper.read_bytes() == old_wrapper
    backups = list(source.parent.glob(".aicoder-update.*/previous-source"))
    assert len(backups) == 1
    assert_dirty_source(backups[0])
    assert (backups[0].parent / "previous-wrapper").read_bytes() == old_wrapper
    assert str(backups[0]) in result.stderr


def test_termux_failed_first_clone_leaves_no_partial_install(termux):
    home, _ = termux
    result = run_install(termux, clone="fail")
    assert result.returncode == 42
    assert not (home / ".local/lib/aicoder-src").exists()
    assert not (home / ".local/bin/aicoder").exists()
    assert not list((home / ".local/lib").glob(".aicoder-update.*"))
