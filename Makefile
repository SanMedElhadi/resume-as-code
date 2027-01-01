TYPST ?= typst

.PHONY: all cv academic validate validate-academic strict strict-academic watch clean

all: cv academic

# ── Professional CV ──────────────────────────────────────────────────────────
cv: validate
	@python3 scripts/merge.py
	$(TYPST) compile --root . templates/resume.typ build/resume.pdf
	@echo "built build/resume.pdf"

# ── Academic CV ──────────────────────────────────────────────────────────────
academic: validate-academic
	@python3 scripts/merge.py --variant academic
	$(TYPST) compile --root . templates/academic.typ build/academic-cv.pdf
	@echo "built build/academic-cv.pdf"

# `make pdf` kept as an alias for the professional CV.
pdf: cv

validate:
	@python3 scripts/validate.py

validate-academic:
	@python3 scripts/validate.py --variant academic

# Release gates: fail if any TODO placeholder survives.
strict:
	@python3 scripts/validate.py --strict

strict-academic:
	@python3 scripts/validate.py --variant academic --strict

watch:
	@python3 scripts/merge.py
	$(TYPST) watch --root . templates/resume.typ build/resume.pdf

watch-academic:
	@python3 scripts/merge.py --variant academic
	$(TYPST) watch --root . templates/academic.typ build/academic-cv.pdf

clean:
	rm -rf build
