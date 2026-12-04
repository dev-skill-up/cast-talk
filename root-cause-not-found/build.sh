#!/usr/bin/env bash
# Build talk.pdf (beamer slides) and handout.pdf (slides with speaker notes)
# from talk.ipynb. Same toolchain as the 2023 talk at the repository root:
# notebook -> markdown (nbconvert) -> LaTeX body (pandoc) -> pdflatex.
set -euo pipefail
cd "$(dirname "$0")"

rm -rf build
mkdir -p build

jupyter nbconvert --to markdown talk.ipynb --output-dir build --output base_talk
pandoc build/base_talk.md --from markdown --to latex --output build/base_talk.tex

{ printf '\\documentclass[ignorenonframetext]{beamer}\n'; cat build/base_talk.tex; } > build/talk.tex
{ printf '\\documentclass{article}\n\\usepackage{beamerarticle}\n'; cat build/base_talk.tex; } > build/handout.tex

for doc in talk handout; do
    # Two passes so beamer navigation and hyperref targets settle.
    for pass in 1 2; do
        (cd build && pdflatex -interaction=nonstopmode -halt-on-error "$doc.tex" > /dev/null) || {
            echo "pdflatex failed for $doc.tex (pass $pass):" >&2
            tail -40 "build/$doc.log" >&2
            exit 1
        }
    done
done

# Slides must fit: any overfull box in the slide deck fails the build.
if grep -n -A2 'Overfull' build/talk.log; then
    echo "Overfull boxes in talk.pdf; shorten the frames above." >&2
    exit 1
fi

cp build/talk.pdf build/handout.pdf .
echo "Built talk.pdf and handout.pdf"
