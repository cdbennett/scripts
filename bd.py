#!/usr/bin/python3

import os
import subprocess
import sys


def main():
    if not try_build_py():
        if not try_cmake():
            sys.stderr.write("Sorry, don't know how to build this project\n")
            sys.exit(1)


def try_build_py():
    for d in walk_directories_to_root(os.getcwd()):
        script = os.path.join(d, "build.py")
        if os.path.exists(script):
            run_python(script, sys.argv[1:])
            return True
    return False


def try_cmake():
    for d in walk_directories_to_root(os.getcwd()):
        script = os.path.join(d, "CMakeLists.txt")
        if os.path.exists(script):
            run_cmake(d, sys.argv[1:])
            return True
    return False


def walk_directories_to_root(path):
    at_top = False
    while not at_top:
        yield path
        parent_path = os.path.dirname(path)
        if parent_path == path:
            at_top = True
        else:
            path = parent_path


def run_python(script, args):
    subprocess.call(["python", script] + args)


def run_cmake(source_dir, args):
    config_args = [x for x in args if x.startswith("-D")]
    build_args = [x for x in args if not x.startswith("-D")]

    build_dir_name = os.getenv("BUILD_DIR_NAME", "build")
    build_dir = os.path.join(source_dir, build_dir_name)
    if not os.path.exists(build_dir):
        os.mkdir(build_dir)
    subprocess.check_call(
            ["cmake", "-G", "Ninja", source_dir] + config_args,
            cwd=build_dir)
    subprocess.check_call(["cmake", "--build", build_dir, "--"] + build_args)


if __name__ == "__main__":
    main()
