#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
#
# Build the pinned AffineScript compiler into .affinescript/compiler.
# scripts/affinescript.sh finds it there; nothing is installed globally.
#
# Needs git, OCaml >= 4.14 and dune >= 3.14, plus the compiler's OCaml
# libraries (menhir, sedlex, ppx_deriving, ppx_sexp_conv, sexplib0, fmt,
# cmdliner, yojson, js_of_ocaml, js_of_ocaml-ppx). With opam on PATH the
# script installs those itself; otherwise they must come from the system
# (for example Debian/Ubuntu: ocaml-dune menhir libmenhir-ocaml-dev
# libsedlex-ocaml-dev libppx-deriving-ocaml-dev libppx-sexp-conv-ocaml-dev
# libsexplib0-ocaml-dev libfmt-ocaml-dev libcmdliner-ocaml-dev
# libyojson-ocaml-dev libjs-of-ocaml-dev js-of-ocaml).
set -euo pipefail

# The only compiler pin. Keep it equal to TOOL_LANE_COMPILER_REF in
# any CI workflow that builds the compiler.
COMPILER_REPO="https://github.com/hyperpolymath/affinescript.git"
COMPILER_REF="4a55253703e13a96a768656a7ed548919c341261"

root=$(cd "$(dirname "$0")/.." && pwd)
dir="$root/.affinescript/compiler"

if [ ! -d "$dir/.git" ]; then
  mkdir -p "$(dirname "$dir")"
  git clone --quiet "$COMPILER_REPO" "$dir"
fi
git -C "$dir" fetch --quiet origin "$COMPILER_REF" 2>/dev/null || git -C "$dir" fetch --quiet origin
git -C "$dir" checkout --quiet --detach "$COMPILER_REF"

cd "$dir"
if command -v opam >/dev/null 2>&1; then
  opam install . --deps-only -y
  opam exec -- dune build bin/main.exe
else
  command -v dune >/dev/null 2>&1 || {
    echo "dune not found: install opam, or the system OCaml packages listed at the top of $0" >&2
    exit 1
  }
  dune build bin/main.exe
fi
"$dir/_build/default/bin/main.exe" --version
echo "AffineScript compiler ready at $dir (pin $COMPILER_REF)"
