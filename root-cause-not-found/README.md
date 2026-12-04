# Root Cause Not Found

Talk for PyCascades Seattle 2027 (25 minutes).

- `talk.ipynb`: the source. Each cell holds a LaTeX beamer frame followed by the speaker notes, written as prose.
- `talk.pdf`: the slides.
- `handout.pdf`: the slides with the speaker notes.

Build both PDFs with `./build.sh`. It needs `jupyter nbconvert`, `pandoc` and `pdflatex` with beamer and TikZ, and fails if any slide is overfull. CI runs the same script on every push (`.github/workflows/root-cause-not-found.yml`).
