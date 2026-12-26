"""Joins the module, the example and the tests into one script for the Studio command bar.

Usage: python tools/bundle.py test|shop > bundle.luau
"""
import pathlib
import sys

root = pathlib.Path(__file__).resolve().parent.parent
mode = sys.argv[1] if len(sys.argv) > 1 else "test"
if mode not in ("test", "shop"):
    sys.exit("mode must be test or shop")


def module(name, path):
    source = (root / path).read_text(encoding="utf8").replace("--!strict\n", "")
    source = source.replace("export type", "type")
    return f"local {name} = (function()\n{source}\nend)()\n"


print(module("Kit", "src/MedievalKit.luau") + module("Shop", "examples/Shop.luau"))
if mode == "test":
    print(module("run", "tests/run.luau") + "local report = run(Kit, Shop)\nprint(report)\nreturn report")
else:
    print('return Shop(Kit, workspace, CFrame.new(0, 0, 0)):GetFullName()')
